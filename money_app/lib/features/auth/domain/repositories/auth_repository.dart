import '../entities/user.dart';
import '../requests/update_customer_request.dart';

abstract class AuthRepository {
  /// [revokeDeviceId] chỉ dùng khi lần đăng nhập trước bị chặn vì hết hạn mức thiết bị:
  /// server sẽ đăng xuất thiết bị đó rồi mới cho vào.
  ///
  /// Ném [DeviceLimitException] kèm danh sách thiết bị khi đã đầy hạn mức.
  Future<String> login(String email, String password, {String? revokeDeviceId});
  Future<String> register(String email, String password, String name);

  /// Mở hộp thoại chọn tài khoản Google. Trả `null` khi người dùng tự đóng hộp thoại —
  /// đó không phải lỗi, chỗ gọi không nên hiện thông báo lỗi cho trường hợp này.
  ///
  /// Ném [DeviceLimitException] kèm danh sách thiết bị khi đã đầy hạn mức, giống [login].
  Future<String?> loginWithGoogle({String? revokeDeviceId});
  Future<void> logout();
  Future<bool> isLoggedIn();
  Future<User?> getCurrentUser();

  /// Đổi mật khẩu; đổi xong server thu hồi mọi phiên nên phải đăng nhập lại.
  Future<void> changePassword(String currentPassword, String newPassword);

  /// Sửa hồ sơ (họ tên, số điện thoại, ngày sinh, địa chỉ). Trả về hồ sơ mới nhất từ
  /// server, không phải bản ghi đã gửi lên — trường nào request không gửi vẫn giữ giá
  /// trị cũ trên server.
  Future<User> updateProfile(UpdateCustomerRequest request);
}
