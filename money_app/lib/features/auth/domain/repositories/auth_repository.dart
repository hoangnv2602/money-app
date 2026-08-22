import '../entities/user.dart';

abstract class AuthRepository {
  /// [revokeDeviceId] chỉ dùng khi lần đăng nhập trước bị chặn vì hết hạn mức thiết bị:
  /// server sẽ đăng xuất thiết bị đó rồi mới cho vào.
  ///
  /// Ném [DeviceLimitException] kèm danh sách thiết bị khi đã đầy hạn mức.
  Future<String> login(String email, String password, {String? revokeDeviceId});
  Future<String> register(String email, String password, String name);
  Future<void> logout();
  Future<bool> isLoggedIn();
  Future<User?> getCurrentUser();

  /// Đổi mật khẩu; đổi xong server thu hồi mọi phiên nên phải đăng nhập lại.
  Future<void> changePassword(String currentPassword, String newPassword);
}
