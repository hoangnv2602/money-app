part of 'auth_cubit.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final User? user;

  const AuthAuthenticated({this.user});

  @override
  List<Object?> get props => [user];
}

class AuthUnauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}

/// Đăng nhập bị chặn vì đã đủ số thiết bị của gói. Mang theo danh sách thiết bị để màn
/// đăng nhập hỏi ngay "đăng xuất cái nào" — lúc này người dùng chưa có token.
class AuthDeviceLimitReached extends AuthState {
  final String message;
  final int maxDevices;
  final List<CustomerDevice> devices;

  const AuthDeviceLimitReached({
    required this.message,
    required this.maxDevices,
    required this.devices,
  });

  @override
  List<Object?> get props => [message, maxDevices, devices.map((d) => d.id).toList()];
}
