import '../entities/email_verification.dart';
import '../entities/user.dart';
import '../requests/update_customer_request.dart';

abstract class AuthRepository {
  /// [revokeDeviceId] chỉ dùng khi lần đăng nhập trước bị chặn vì hết hạn mức thiết bị:
  /// server sẽ đăng xuất thiết bị đó rồi mới cho vào.
  ///
  /// Ném [DeviceLimitException] kèm danh sách thiết bị khi đã đầy hạn mức.
  Future<String> login(String email, String password, {String? revokeDeviceId});

  /// Bước một của đăng ký: gửi mã tới email. Chưa tạo tài khoản nào.
  Future<EmailVerification> sendRegistrationCode(String email);

  /// Bước hai: đúng [code] thì tài khoản mới được tạo.
  Future<String> register(String email, String password, String name, String code);

  /// Mở hộp thoại chọn tài khoản Google. Trả `null` khi người dùng tự đóng hộp thoại —
  /// đó không phải lỗi, chỗ gọi không nên hiện thông báo lỗi cho trường hợp này.
  ///
  /// Ném [DeviceLimitException] kèm danh sách thiết bị khi đã đầy hạn mức, giống [login].
  Future<String?> loginWithGoogle({String? revokeDeviceId});
  Future<void> logout();
  Future<bool> isLoggedIn();
  Future<User?> getCurrentUser();

  /// Hồ sơ lưu trong máy từ lần tải gần nhất, không gọi mạng.
  Future<User?> getCachedUser();

  /// Đổi mật khẩu. [logoutAllDevices] true thì server thu hồi mọi phiên (kể cả phiên
  /// hiện tại) nên phải đăng nhập lại khắp nơi; false thì giữ nguyên đăng nhập.
  Future<void> changePassword(
    String currentPassword,
    String newPassword, {
    required bool logoutAllDevices,
  });

  /// Gửi email kèm liên kết đặt lại mật khẩu. Không cho biết email có tồn tại hay không.
  Future<void> forgotPassword(String email);

  /// Gửi mã 6 số tới email của người đang đăng nhập.
  Future<EmailVerification> sendEmailVerification();
  Future<void> confirmEmail(String code);

  /// Xoá vĩnh viễn tài khoản và dữ liệu trong máy, xác nhận bằng mật khẩu.
  Future<void> deleteAccount(String password);

  /// Như [deleteAccount] nhưng xác nhận bằng Google, cho tài khoản không có mật khẩu.
  /// Trả false khi người dùng tự đóng hộp chọn tài khoản.
  Future<bool> deleteAccountWithGoogle();

  /// Sửa hồ sơ (họ tên, số điện thoại, ngày sinh, địa chỉ). Trả về hồ sơ mới nhất từ
  /// server, không phải bản ghi đã gửi lên — trường nào request không gửi vẫn giữ giá
  /// trị cũ trên server.
  Future<User> updateProfile(UpdateCustomerRequest request);
}
