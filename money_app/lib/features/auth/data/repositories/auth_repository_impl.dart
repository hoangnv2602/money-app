import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/auth/google_sign_in_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/requests/update_customer_request.dart';
import '../datasources/auth_remote_datasource.dart';

/// Auth repository implementation with offline-first approach
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final FlutterSecureStorage secureStorage;

  /// Không dựng `GoogleSignIn` trong constructor: plugin web tự kiểm `clientId` ngay lúc
  /// khởi tạo (không đợi tới lúc gọi `signIn()`), nên dựng sớm là app đứng ngay lúc vào
  /// màn đăng nhập khi web chưa có Client ID thật — dựng muộn, chỉ khi thật sự cần.
  GoogleSignIn? _googleSignIn;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.secureStorage,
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
  Future<String> register(String email, String password, String name) async {
    // Đăng ký cũng trả về cặp token dùng được ngay, không cần gọi login thêm lần nữa.
    return _storeTokens(await remoteDataSource.register(email, password, name));
  }

  @override
  Future<String?> loginWithGoogle({String? revokeDeviceId}) async {
    // `GoogleSignIn` ném lỗi native khó hiểu khi thiếu clientId trên web — chặn sớm
    // bằng thông điệp tiếng Việt rõ ràng thay vì để lỗi đó lọt ra ngoài.
    if (kIsWeb && !GoogleSignInWebClientId.isConfigured) {
      throw const AppException(
        'Đăng nhập Google chưa được cấu hình trên nền tảng web.',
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
        'Google không trả về idToken — không xác thực được với server.',
      );
    }

    return _storeTokens(
      await remoteDataSource.loginWithGoogle(
        idToken,
        revokeDeviceId: revokeDeviceId,
      ),
    );
  }

  /// Lưu cả access token lẫn refresh token. Thiếu refresh token thì sau khi access
  /// token hết hạn (mặc định 60 phút) mọi API sẽ trả 401 mà app không tự phục hồi được.
  Future<String> _storeTokens(Map<String, dynamic> data) async {
    final token =
        data['accessToken'] as String? ?? data['token'] as String? ?? '';
    final refreshToken = data['refreshToken'] as String? ?? '';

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
  }

  @override
  Future<bool> isLoggedIn() async {
    final token = await secureStorage.read(key: StorageKeys.authToken);
    return token != null && token.isNotEmpty;
  }

  @override
  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    await remoteDataSource.changePassword(currentPassword, newPassword);

    // Server đã thu hồi mọi refresh token; xoá luôn phiên ở máy để app về màn đăng nhập.
    await secureStorage.delete(key: StorageKeys.authToken);
    await secureStorage.delete(key: StorageKeys.refreshToken);
  }

  @override
  Future<User?> getCurrentUser() async {
    try {
      return await remoteDataSource.getCurrentUser();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<User> updateProfile(UpdateCustomerRequest request) {
    return remoteDataSource.updateProfile(request);
  }
}
