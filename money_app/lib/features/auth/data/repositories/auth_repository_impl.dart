import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

/// Auth repository implementation with offline-first approach
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final FlutterSecureStorage secureStorage;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.secureStorage,
  });

  @override
  Future<String> login(String email, String password, {String? revokeDeviceId}) async {
    return _storeTokens(
      await remoteDataSource.login(email, password, revokeDeviceId: revokeDeviceId),
    );
  }

  @override
  Future<String> register(String email, String password, String name) async {
    // Đăng ký cũng trả về cặp token dùng được ngay, không cần gọi login thêm lần nữa.
    return _storeTokens(await remoteDataSource.register(email, password, name));
  }

  /// Lưu cả access token lẫn refresh token. Thiếu refresh token thì sau khi access
  /// token hết hạn (mặc định 60 phút) mọi API sẽ trả 401 mà app không tự phục hồi được.
  Future<String> _storeTokens(Map<String, dynamic> data) async {
    final token = data['accessToken'] as String? ?? data['token'] as String? ?? '';
    final refreshToken = data['refreshToken'] as String? ?? '';

    await secureStorage.write(key: StorageKeys.authToken, value: token);

    if (refreshToken.isNotEmpty) {
      await secureStorage.write(key: StorageKeys.refreshToken, value: refreshToken);
    }

    return token;
  }

  @override
  Future<void> logout() async {
    try {
      // Gửi kèm refresh token để server thu hồi đúng phiên này, không đá các thiết bị khác.
      final refreshToken = await secureStorage.read(key: StorageKeys.refreshToken);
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
  Future<void> changePassword(String currentPassword, String newPassword) async {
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
}