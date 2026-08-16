import '../../../../core/network/api_service.dart';
import '../../domain/entities/user.dart';

/// Abstract interface for auth remote data source
abstract class AuthRemoteDataSource {
  Future<Map<String, dynamic>> login(String email, String password);
  Future<Map<String, dynamic>> register(String email, String password, String name);
  Future<void> logout({String? refreshToken});

  /// Đổi mật khẩu khi đang đăng nhập.
  Future<void> changePassword(String currentPassword, String newPassword);
  Future<User> getCurrentUser();
}

/// Implementation using ApiService
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiService _apiService;

  AuthRemoteDataSourceImpl(this._apiService);

  @override
  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _apiService.post(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    return response.data as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> register(
    String email,
    String password,
    String name,
  ) async {
    final response = await _apiService.post(
      '/auth/register',
      // API nhận 'fullName'; gửi 'name' thì tài khoản tạo ra có họ tên rỗng.
      data: {'email': email, 'password': password, 'fullName': name},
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
  Future<void> changePassword(String currentPassword, String newPassword) async {
    await _apiService.post(
      '/auth/change-password',
      data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );
  }

  @override
  Future<User> getCurrentUser() async {
    final response = await _apiService.get('/auth/me');
    final data = response.data as Map<String, dynamic>;

    // /auth/me trả { customer, admin, isAdmin }: token của app luôn là customer,
    // nhưng vẫn đọc cả hai nhánh để dùng chung được với tài khoản admin.
    final profile = (data['customer'] ?? data['admin']) as Map<String, dynamic>?;
    if (profile == null) {
      throw StateError('/auth/me không trả về hồ sơ người dùng');
    }

    return User.fromJson(profile);
  }
}