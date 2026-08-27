import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/google_logo.dart';
import '../../../device/presentation/widgets/device_limit_sheet.dart';
import '../cubit/auth_cubit.dart';
import '../../../../core/utils/app_log.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  /// Tài khoản mẫu do `dotnet run --project src/DDD.DbMigrator -- demo` tạo ra.
  /// Chỉ điền sẵn ở bản debug — bản release luôn mở form trống, không đưa thông tin
  /// đăng nhập vào ứng dụng giao cho người dùng.
  static const _demoEmail = 'demo@supperapp.com';
  static const _demoPassword = 'Demo@12345';

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController(text: kDebugMode ? _demoEmail : '');
  final _passwordController = TextEditingController(text: kDebugMode ? _demoPassword : '');
  bool _obscurePassword = true;
  bool _isLogin = true;
  final _nameController = TextEditingController();

  /// Hết hạn mức thiết bị có thể xảy ra sau lượt đăng nhập bằng mật khẩu lẫn Google —
  /// cần nhớ lượt nào vừa chạy để `_askWhichDeviceToRevoke` gọi lại đúng cách.
  bool _lastAttemptWasGoogle = false;

  late final AuthCubit _authCubit;

  @override
  void initState() {
    super.initState();
    _authCubit = sl<AuthCubit>();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _authCubit.close();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    _lastAttemptWasGoogle = false;
    try {
      if (_isLogin) {
        await _authCubit.login(_emailController.text, _passwordController.text);
      } else {
        await _authCubit.register(
          _emailController.text,
          _passwordController.text,
          _nameController.text,
        );
      }
    } catch (e) {
      if (mounted) {
        AppLog.error('Lỗi: ${AppException.from(e).message}');
      }
    }
  }

  Future<void> _submitGoogle() async {
    _lastAttemptWasGoogle = true;
    try {
      await _authCubit.loginWithGoogle();
    } catch (e) {
      if (mounted) {
        AppLog.error('Lỗi: ${AppException.from(e).message}');
      }
    }
  }

  /// Hết hạn mức thiết bị: hỏi ngay muốn đăng xuất cái nào rồi đăng nhập lại kèm lựa
  /// chọn đó. Không tự chọn hộ — đăng xuất sai thiết bị là người dùng mất phiên đang dùng.
  Future<void> _askWhichDeviceToRevoke(AuthDeviceLimitReached state) async {
    final revokeDeviceId = await showDeviceLimitSheet(
      context,
      message: state.message,
      maxDevices: state.maxDevices,
      devices: state.devices,
    );

    if (!mounted || revokeDeviceId == null) return;

    if (_lastAttemptWasGoogle) {
      await _authCubit.loginWithGoogle(revokeDeviceId: revokeDeviceId);
    } else {
      await _authCubit.login(
        _emailController.text,
        _passwordController.text,
        revokeDeviceId: revokeDeviceId,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthCubit>.value(
      value: _authCubit,
      child: Scaffold(
        body: SafeArea(
          child: BlocListener<AuthCubit, AuthState>(
            listener: (context, state) {
              if (state is AuthAuthenticated) {
                context.go('/main');
              } else if (state is AuthDeviceLimitReached) {
                _askWhichDeviceToRevoke(state);
              } else if (state is AuthError) {
                AppLog.error(state.message);
              }
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 60),
                    Icon(
                      Icons.account_balance_wallet,
                      size: 80,
                      color: AppTheme.primaryColor,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      _isLogin ? 'Chào mừng trở lại' : 'Tạo tài khoản mới',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isLogin
                          ? 'Đăng nhập để quản lý tài chính'
                          : 'Đăng ký để bắt đầu sử dụng',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 48),
                    if (!_isLogin) ...[
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Họ và tên',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        textInputAction: TextInputAction.next,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Vui lòng nhập họ tên';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                    ],
                    TextFormField(
                      controller: _emailController,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Vui lòng nhập email';
                        }
                        if (!value.contains('@')) {
                          return 'Vui lòng nhập email hợp lệ';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _passwordController,
                      decoration: InputDecoration(
                        labelText: 'Mật khẩu',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() => _obscurePassword = !_obscurePassword);
                          },
                        ),
                      ),
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Vui lòng nhập mật khẩu';
                        }
                        if (value.length < 6) {
                          return 'Mật khẩu phải có ít nhất 6 ký tự';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 32),
                    BlocBuilder<AuthCubit, AuthState>(
                      builder: (context, state) {
                        final isLoading = state is AuthLoading;

                        return ElevatedButton(
                          onPressed: isLoading ? null : _submit,
                          child: isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(_isLogin ? 'Đăng nhập' : 'Tạo tài khoản'),
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'Hoặc',
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 24),
                    BlocBuilder<AuthCubit, AuthState>(
                      builder: (context, state) {
                        final isLoading = state is AuthLoading;

                        return OutlinedButton(
                          onPressed: isLoading ? null : _submitGoogle,
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppTheme.textPrimary,
                            side: const BorderSide(color: Color(0xFFE2E8F0)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const GoogleLogo(size: 20),
                              const SizedBox(width: 12),
                              Text(
                                'Tiếp tục với Google',
                                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                      color: AppTheme.textPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () => setState(() => _isLogin = !_isLogin),
                      child: Text(
                        _isLogin
                            ? 'Chưa có tài khoản? Đăng ký'
                            : 'Đã có tài khoản? Đăng nhập',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
