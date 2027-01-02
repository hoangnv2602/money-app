import 'dart:async';

import 'package:equatable/equatable.dart';
import '../../../../core/cubit/safe_cubit.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../device/domain/entities/customer_device.dart';
import '../../domain/entities/email_verification.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/requests/update_customer_request.dart';

part 'auth_state.dart';

class AuthCubit extends SafeCubit<AuthState> {
  final AuthRepository _repository;

  AuthCubit(this._repository) : super(AuthInitial());

  /// [revokeDeviceId] là thiết bị người dùng vừa chọn đăng xuất để nhường chỗ.
  Future<void> login(
    String email,
    String password, {
    String? revokeDeviceId,
  }) async {
    emit(AuthLoading());
    try {
      await _repository.login(email, password, revokeDeviceId: revokeDeviceId);
      final user = await _repository.getCurrentUser();
      emit(AuthAuthenticated(user: user));
    } catch (e) {
      final failure = AppException.from(e);

      // Hết hạn mức thiết bị không phải lỗi để đọc rồi bỏ qua: màn hình cần danh sách
      // thiết bị để hỏi người dùng muốn đăng xuất cái nào.
      if (failure is DeviceLimitException) {
        emit(
          AuthDeviceLimitReached(
            message: failure.message,
            maxDevices: failure.maxDevices,
            devices: failure.devices,
          ),
        );
        return;
      }

      emit(AuthError(failure.message));
    }
  }

  /// [revokeDeviceId] giống [login] — dùng khi thử lại sau khi đã chọn thiết bị nhường chỗ.
  Future<void> loginWithGoogle({String? revokeDeviceId}) async {
    emit(AuthLoading());
    try {
      final token = await _repository.loginWithGoogle(
        revokeDeviceId: revokeDeviceId,
      );
      if (token == null) {
        // Người dùng tự đóng hộp chọn tài khoản Google — quay lại màn đăng nhập bình
        // thường, không phải lỗi nên không emit AuthError.
        emit(AuthUnauthenticated());
        return;
      }

      final user = await _repository.getCurrentUser();
      emit(AuthAuthenticated(user: user));
    } catch (e) {
      final failure = AppException.from(e);

      if (failure is DeviceLimitException) {
        emit(
          AuthDeviceLimitReached(
            message: failure.message,
            maxDevices: failure.maxDevices,
            devices: failure.devices,
          ),
        );
        return;
      }

      emit(AuthError(failure.message));
    }
  }

  /// Null khi không gửi được; lý do nằm ở [AuthError].
  Future<EmailVerification?> sendRegistrationCode(String email) async {
    emit(AuthLoading());
    try {
      final sent = await _repository.sendRegistrationCode(email);
      emit(AuthUnauthenticated());
      return sent;
    } catch (e) {
      emit(AuthError(AppException.from(e).message));
      return null;
    }
  }

  /// Không tự bắt lỗi và không đổi trạng thái: màn nhập mã đang mở phía trên tự hiện lỗi,
  /// đóng nó xong thì chỗ gọi mới [checkAuthStatus] để vào app.
  Future<void> register(String email, String password, String name, String code) =>
      _repository.register(email, password, name, code);

  Future<void> logout() async {
    try {
      await _repository.logout();
    } catch (_) {}
    emit(AuthUnauthenticated());
  }

  /// Đổi mật khẩu. [logoutAllDevices] true thì server đã thu hồi mọi phiên (kể cả phiên
  /// hiện tại) nên đưa app về trạng thái chưa đăng nhập; false thì giữ nguyên đăng nhập,
  /// không đổi state.
  Future<void> changePassword(
    String currentPassword,
    String newPassword, {
    required bool logoutAllDevices,
  }) async {
    await _repository.changePassword(
      currentPassword,
      newPassword,
      logoutAllDevices: logoutAllDevices,
    );
    if (logoutAllDevices) emit(AuthUnauthenticated());
  }

  /// Không tự bắt lỗi, giống [changePassword]: màn hình tự hiện lỗi ngay tại form.
  Future<void> forgotPassword(String email) => _repository.forgotPassword(email);

  Future<void> deleteAccount(String password) async {
    await _repository.deleteAccount(password);
    emit(AuthUnauthenticated());
  }

  Future<void> deleteAccountWithGoogle() async {
    if (await _repository.deleteAccountWithGoogle()) emit(AuthUnauthenticated());
  }

  /// Sửa hồ sơ; không tự bắt lỗi — màn hình gọi tự `try/catch` và báo lỗi theo quy ước
  /// chung của app (AppLog, không SnackBar), giống [changePassword].
  Future<void> updateProfile(UpdateCustomerRequest request) async {
    final user = await _repository.updateProfile(request);
    emit(AuthAuthenticated(user: user));
  }

  /// Đọc lại hồ sơ mà không qua trạng thái đang tải, để màn hình không nháy.
  Future<void> refreshUser() async {
    final user = await _repository.getCurrentUser();
    if (user != null) emit(AuthAuthenticated(user: user));
  }

  Future<void> checkAuthStatus() async {
    emit(AuthLoading());
    final isLoggedIn = await _repository.isLoggedIn();
    if (isLoggedIn) {
      // Có hồ sơ trong máy thì vào app luôn, hỏi server sau: chờ server là đứng ở màn chào khi mất mạng.
      if (await _repository.getCachedUser() case final cached?) {
        emit(AuthAuthenticated(user: cached));
        unawaited(refreshUser());
        return;
      }
      final user = await _repository.getCurrentUser();
      emit(AuthAuthenticated(user: user));
    } else {
      emit(AuthUnauthenticated());
    }
  }

  bool get isAuthenticated => state is AuthAuthenticated;
}
