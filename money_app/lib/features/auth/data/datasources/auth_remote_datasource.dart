import '../../../../core/device/device_identity.dart';
import '../../../../core/network/api_service.dart';
import '../../domain/entities/email_verification.dart';
import '../../domain/entities/user.dart';
import '../../domain/requests/update_customer_request.dart';

/// Abstract interface for auth remote data source
abstract class AuthRemoteDataSource {
  /// [revokeDeviceId] là thiết bị người dùng chọn đăng xuất để nhường chỗ, sau khi lần
  /// gọi trước trả về DEVICE_LIMIT_REACHED.
  Future<Map<String, dynamic>> login(
    String email,
    String password, {
    String? revokeDeviceId,
  });

  Future<EmailVerification> sendRegistrationCode(String email);

  Future<Map<String, dynamic>> register(
    String email,
    String password,
    String name,
    String code,
  );

  /// [idToken] lấy từ Google SDK phía client sau khi người dùng chọn tài khoản.
  Future<Map<String, dynamic>> loginWithGoogle(
    String idToken, {
    String? revokeDeviceId,
  });

  Future<void> logout({String? refreshToken});

  /// Đổi mật khẩu khi đang đăng nhập. [logoutAllDevices] true thì server thu hồi mọi
  /// phiên (kể cả phiên hiện tại); false thì chỉ đổi mật khẩu, giữ nguyên đăng nhập.
  Future<void> changePassword(
    String currentPassword,
    String newPassword, {
    required bool logoutAllDevices,
  });

  /// Gửi email kèm liên kết đặt lại mật khẩu.
  Future<void> forgotPassword(String email);

  Future<EmailVerification> sendEmailVerification();
  Future<void> confirmEmail(String code);

  /// Xoá vĩnh viễn tài khoản; chỉ cần một trong hai cách xác nhận.
  Future<void> deleteAccount({String? password, String? googleIdToken});

  Future<User> getCurrentUser();

  /// Sửa hồ sơ (họ tên, số điện thoại, ngày sinh, địa chỉ). Trường nào null trong
  /// request nghĩa là không đổi.
  Future<User> updateProfile(UpdateCustomerRequest request);
}

/// Implementation using ApiService
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiService _apiService;
  final DeviceIdentity _deviceIdentity;

  AuthRemoteDataSourceImpl(this._apiService, this._deviceIdentity);

  @override
  Future<Map<String, dynamic>> login(
    String email,
    String password, {
    String? revokeDeviceId,
  }) async {
    // Thiếu thông tin thiết bị thì API trả 400: hạn mức theo gói không đếm được nếu
    // không biết đây là thiết bị nào.
    final device = await _deviceIdentity.current();

    final response = await _apiService.post(
      '/auth/login',
      data: {
        'email': email,
        'password': password,
        'device': device.toJson(),
        'revokeDeviceId': ?revokeDeviceId,
      },
    );
    return response.data as Map<String, dynamic>;
  }

  @override
  Future<EmailVerification> sendRegistrationCode(String email) async {
    final response = await _apiService.post('/auth/register/code', data: {'email': email});
    return EmailVerification.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<Map<String, dynamic>> register(
    String email,
    String password,
    String name,
    String code,
  ) async {
    final response = await _apiService.post(
      '/auth/register',
      // API nhận 'fullName'; gửi 'name' thì tài khoản tạo ra có họ tên rỗng.
      data: {
        'email': email,
        'password': password,
        'fullName': name,
        'code': code,
        // Đăng ký cũng trả refresh token dùng được ngay, nên thiết bị phải được ghi
        // nhận từ đây chứ không chờ lần đăng nhập sau.
        'device': (await _deviceIdentity.current()).toJson(),
      },
    );
    return response.data as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> loginWithGoogle(
    String idToken, {
    String? revokeDeviceId,
  }) async {
    final response = await _apiService.post(
      '/auth/google',
      data: {
        'idToken': idToken,
        'device': (await _deviceIdentity.current()).toJson(),
        'revokeDeviceId': ?revokeDeviceId,
      },
    );
    return response.data as Map<String, dynamic>;
  }

  @override
  Future<void> logout({String? refreshToken}) async {
    await _apiService.post(
      '/auth/logout',
      data: {'refreshToken': refreshToken},
    );
  }

  @override
  Future<void> changePassword(
    String currentPassword,
    String newPassword, {
    required bool logoutAllDevices,
  }) async {
    await _apiService.post(
      '/auth/change-password',
      data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
        'logoutAllDevices': logoutAllDevices,
      },
    );
  }

  @override
  Future<void> forgotPassword(String email) async {
    await _apiService.post('/auth/forgot-password', data: {'email': email});
  }

  @override
  Future<EmailVerification> sendEmailVerification() async {
    final response = await _apiService.post('/auth/email-verification');
    return EmailVerification.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> confirmEmail(String code) async {
    await _apiService.post('/auth/email-verification/confirm', data: {'code': code});
  }

  @override
  Future<void> deleteAccount({String? password, String? googleIdToken}) async {
    await _apiService.post(
      '/auth/delete-account',
      data: {'password': ?password, 'googleIdToken': ?googleIdToken},
    );
  }

  @override
  Future<User> getCurrentUser() async {
    final response = await _apiService.get('/auth/me');
    return _userFromCurrentUserDto(response.data as Map<String, dynamic>);
  }

  @override
  Future<User> updateProfile(UpdateCustomerRequest request) async {
    final response = await _apiService.put(
      '/auth/profile',
      data: request.toJson(),
    );
    return _userFromCurrentUserDto(response.data as Map<String, dynamic>);
  }

  /// `/auth/me` và `/auth/profile` đều trả { customer, admin, isAdmin }: token của app
  /// luôn là customer, nhưng vẫn đọc cả hai nhánh để dùng chung được với tài khoản admin.
  User _userFromCurrentUserDto(Map<String, dynamic> data) {
    final profile =
        (data['customer'] ?? data['admin']) as Map<String, dynamic>?;
    if (profile == null) {
      throw StateError('Không nhận được hồ sơ người dùng từ server');
    }

    return User.fromJson(profile);
  }
}
