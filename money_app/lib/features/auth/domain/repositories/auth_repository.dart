import '../entities/user.dart';

abstract class AuthRepository {
  Future<String> login(String email, String password);
  Future<String> register(String email, String password, String name);
  Future<void> logout();
  Future<bool> isLoggedIn();
  Future<User?> getCurrentUser();

  /// Đổi mật khẩu; đổi xong server thu hồi mọi phiên nên phải đăng nhập lại.
  Future<void> changePassword(String currentPassword, String newPassword);
}
