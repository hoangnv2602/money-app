import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/auth/google_sign_in_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/local_data_owner.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/sync/record_cache.dart';
import '../../domain/entities/email_verification.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/requests/update_customer_request.dart';
import '../datasources/auth_remote_datasource.dart';
import '../../../../core/locale/app_text.dart';

/// Auth repository implementation with offline-first approach
class AuthRepositoryImpl implements AuthRepository {
  static const _profileCache = 'profile';

  final AuthRemoteDataSource remoteDataSource;
  final FlutterSecureStorage secureStorage;
  final LocalDataOwner localData;
  final RecordCache cache;

  /// Dọn những gì còn chạy ngoài app sau khi đăng xuất, như lịch báo nhắc nhở.
  final Future<void> Function()? onSessionEnded;

  /// Không dựng `GoogleSignIn` trong constructor: plugin web tự kiểm `clientId` ngay lúc
  /// khởi tạo (không đợi tới lúc gọi `signIn()`), nên dựng sớm là app đứng ngay lúc vào
  /// màn đăng nhập khi web chưa có Client ID thật — dựng muộn, chỉ khi thật sự cần.
  GoogleSignIn? _googleSignIn;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.secureStorage,
    required this.localData,
    required this.cache,
    this.onSessionEnded,
  });

  GoogleSignIn get _googleSignInInstance => _googleSignIn ??= GoogleSignIn(
    clientId: kIsWeb && GoogleSignInWebClientId.isConfigured
        ? GoogleSignInWebClientId.value
        : null,
    scopes: const ['email'],
  );

  @override
  Future<String> login(
    String email,
    String password, {
    String? revokeDeviceId,
  }) async {
    return _storeTokens(
      await remoteDataSource.login(
        email,
        password,
        revokeDeviceId: revokeDeviceId,
      ),
    );
  }

  @override
  Future<EmailVerification> sendRegistrationCode(String email) =>
      remoteDataSource.sendRegistrationCode(email);

  @override
  Future<String> register(String email, String password, String name, String code) async {
    // Đăng ký cũng trả về cặp token dùng được ngay, không cần gọi login thêm lần nữa.
    return _storeTokens(await remoteDataSource.register(email, password, name, code));
  }

  @override
  Future<String?> loginWithGoogle({String? revokeDeviceId}) async {
    final idToken = await _pickGoogleIdToken();
    if (idToken == null) return null;

    return _storeTokens(
      await remoteDataSource.loginWithGoogle(
        idToken,
        revokeDeviceId: revokeDeviceId,
      ),
    );
  }

  /// Mở hộp chọn tài khoản Google. Null khi người dùng tự đóng nó.
  Future<String?> _pickGoogleIdToken() async {
    // `GoogleSignIn` ném lỗi native khó hiểu khi thiếu clientId trên web — chặn sớm
    // bằng thông điệp tiếng Việt rõ ràng thay vì để lỗi đó lọt ra ngoài.
    if (kIsWeb && !GoogleSignInWebClientId.isConfigured) {
      throw AppException(
        appText.googleNotConfigured,
      );
    }

    final googleSignIn = _googleSignInInstance;

    // Đăng xuất tài khoản Google đã cache trước: người vừa chọn "đăng xuất" trong app
    // rồi bấm "đăng nhập Google" lại phải thấy hộp chọn tài khoản, không tự động vào
    // lại đúng tài khoản Google trước đó.
    await googleSignIn.signOut();

    final account = await googleSignIn.signIn();
    if (account == null) return null;

    final idToken = (await account.authentication).idToken;
    if (idToken == null) {
      throw StateError(
        appText.googleNoToken,
      );
    }

    return idToken;
  }

  /// Lưu cả access token lẫn refresh token. Thiếu refresh token thì sau khi access
  /// token hết hạn (mặc định 60 phút) mọi API sẽ trả 401 mà app không tự phục hồi được.
  Future<String> _storeTokens(Map<String, dynamic> data) async {
    final token =
        data['accessToken'] as String? ?? data['token'] as String? ?? '';
    final refreshToken = data['refreshToken'] as String? ?? '';

    // Trước khi ghi token: từ lúc có token là các màn bắt đầu đọc dữ liệu trong máy.
    final customer = data['customer'] as Map<String, dynamic>?;
    if (customer?['id'] case final String customerId) await localData.claim(customerId);

    await secureStorage.write(key: StorageKeys.authToken, value: token);

    if (refreshToken.isNotEmpty) {
      await secureStorage.write(
        key: StorageKeys.refreshToken,
        value: refreshToken,
      );
    }

    return token;
  }

  @override
  Future<void> logout() async {
    try {
      // Gửi kèm refresh token để server thu hồi đúng phiên này, không đá các thiết bị khác.
      final refreshToken = await secureStorage.read(
        key: StorageKeys.refreshToken,
      );
      await remoteDataSource.logout(refreshToken: refreshToken);
    } catch (_) {}
    await secureStorage.delete(key: StorageKeys.authToken);
    await secureStorage.delete(key: StorageKeys.refreshToken);
    await onSessionEnded?.call();
  }

  @override
  Future<bool> isLoggedIn() async {
    final token = await secureStorage.read(key: StorageKeys.authToken);
    return token != null && token.isNotEmpty;
  }

  @override
  Future<void> changePassword(
    String currentPassword,
    String newPassword, {
    required bool logoutAllDevices,
  }) async {
    await remoteDataSource.changePassword(
      currentPassword,
      newPassword,
      logoutAllDevices: logoutAllDevices,
    );

    if (!logoutAllDevices) return;

    // Server đã thu hồi mọi refresh token; xoá luôn phiên ở máy để app về màn đăng nhập.
    await secureStorage.delete(key: StorageKeys.authToken);
    await secureStorage.delete(key: StorageKeys.refreshToken);
    await onSessionEnded?.call();
  }

  @override
  Future<void> forgotPassword(String email) => remoteDataSource.forgotPassword(email);

  @override
  Future<EmailVerification> sendEmailVerification() => remoteDataSource.sendEmailVerification();

  @override
  Future<void> confirmEmail(String code) => remoteDataSource.confirmEmail(code);

  @override
  Future<void> deleteAccount(String password) async {
    await remoteDataSource.deleteAccount(password: password);
    await _forgetEverything();
  }

  @override
  Future<bool> deleteAccountWithGoogle() async {
    final idToken = await _pickGoogleIdToken();
    if (idToken == null) return false;

    await remoteDataSource.deleteAccount(googleIdToken: idToken);
    await _forgetEverything();
    return true;
  }

  /// Xoá token trước, dữ liệu sau: còn token thì các màn đang mở thấy máy trống sẽ gọi
  /// API tải lại bằng một tài khoản không còn tồn tại.
  Future<void> _forgetEverything() async {
    await secureStorage.delete(key: StorageKeys.authToken);
    await secureStorage.delete(key: StorageKeys.refreshToken);
    await onSessionEnded?.call();
    await localData.wipe();
  }

  @override
  Future<User?> getCurrentUser() async {
    try {
      final user = await remoteDataSource.getCurrentUser();
      await localData.adopt(user.id);
      await cache.replaceAll(_profileCache, [user.toJson()]);
      return user;
    } catch (e) {
      if (!AppException.from(e).isOffline) return null;
      return getCachedUser();
    }
  }

  @override
  Future<User?> getCachedUser() async =>
      (await cache.read(_profileCache)).map(User.fromJson).firstOrNull;

  @override
  Future<User> updateProfile(UpdateCustomerRequest request) async {
    final user = await remoteDataSource.updateProfile(request);
    await cache.replaceAll(_profileCache, [user.toJson()]);
    return user;
  }
}
