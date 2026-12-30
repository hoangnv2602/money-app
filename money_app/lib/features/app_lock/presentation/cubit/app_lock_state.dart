part of 'app_lock_cubit.dart';

class AppLockState extends Equatable {
  /// Đã đặt mã PIN.
  final bool enabled;
  final bool biometric;

  /// Đang che app, chờ mở khoá.
  final bool locked;

  /// Nhập sai quá nhiều: tới lúc này mới được thử tiếp.
  final DateTime? retryAt;

  const AppLockState({
    this.enabled = false,
    this.biometric = false,
    this.locked = false,
    this.retryAt,
  });

  @override
  List<Object?> get props => [enabled, biometric, locked, retryAt];
}
