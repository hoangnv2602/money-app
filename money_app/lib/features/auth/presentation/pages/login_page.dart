import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/auth/google_sign_in_config.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/widgets/form_save_bar.dart';
import '../../../../core/widgets/google_logo.dart';
import '../../../../core/widgets/legal_links.dart';
import '../../../device/presentation/widgets/device_limit_sheet.dart';
import '../cubit/auth_cubit.dart';
import 'forgot_password_page.dart';
import 'verify_email_page.dart';
import '../../../../core/utils/app_log.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/utils/category_icon_set.dart';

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
  final _emailController = TextEditingController(
    text: kDebugMode ? _demoEmail : '',
  );
  final _passwordController = TextEditingController(
    text: kDebugMode ? _demoPassword : '',
  );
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
        await VerifyEmailPage.register(
          context,
          _authCubit,
          email: _emailController.text,
          password: _passwordController.text,
          name: _nameController.text,
        );
      }
    } catch (e) {
      if (mounted) {
        AppLog.error('Lỗi: ${AppException.from(e).message}');
      }
    }
  }

  void _openForgotPassword() => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) =>
          ForgotPasswordPage(initialEmail: _emailController.text.trim()),
    ),
  );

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
    final l10n = AppLocalizations.of(context)!;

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
                    const Center(child: AppLogo(size: 64)),
                    const SizedBox(height: 16),
                    Text(
                      _isLogin
                          ? l10n.loginWelcomeBack
                          : l10n.loginCreateAccount,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isLogin
                          ? l10n.loginSubtitleLogin
                          : l10n.loginSubtitleRegister,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    FormCard(
                      children: [
                        if (!_isLogin) ...[
                          FormTextField(
                            key: ValueKey(_nameController),
                            controller: _nameController,
                            icon: AppIcon.person,
                            label: l10n.fullName,
                            hintText: l10n.pleaseEnterFullName,
                            textInputAction: TextInputAction.next,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return l10n.pleaseEnterFullName;
                              }
                              return null;
                            },
                          ),
                          const FormDivider(),
                        ],
                        FormTextField(
                          key: ValueKey(_emailController),
                          controller: _emailController,
                          icon: AppIcon.mail,
                          label: l10n.email,
                          hintText: l10n.pleaseEnterEmail,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return l10n.pleaseEnterEmail;
                            }
                            if (!value.contains('@')) {
                              return l10n.pleaseEnterValidEmail;
                            }
                            return null;
                          },
                        ),
                        const FormDivider(),
                        FormTextField(
                          key: ValueKey(_passwordController),
                          controller: _passwordController,
                          icon: AppIcon.lock,
                          label: l10n.password,
                          isPassword: true,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _submit(),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return l10n.pleaseEnterPassword;
                            }
                            if (value.length < 6) {
                              return l10n.passwordTooShort;
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                    if (_isLogin)
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton(
                          onPressed: _openForgotPassword,
                          style: TextButton.styleFrom(backgroundColor: Colors.transparent),
                          child: Text(l10n.forgotPassword),
                        ),
                      ),
                    SizedBox(height: _isLogin ? 4 : 24),
                    BlocBuilder<AuthCubit, AuthState>(
                      builder: (context, state) => switch (state) {
                        AuthError(:final message) => Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: FormErrorBox(message),
                        ),
                        _ => const SizedBox.shrink(),
                      },
                    ),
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
                              : Text(
                                  _isLogin ? l10n.login : l10n.createAccount,
                                ),
                        );
                      },
                    ),
                    if (canSignInWithGoogle) ...[
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: Divider(color: AppTheme.textSecondary.withValues(alpha: 0.35))),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              l10n.or,
                              style: TextStyle(color: AppTheme.textSecondary),
                            ),
                          ),
                          Expanded(child: Divider(color: AppTheme.textSecondary.withValues(alpha: 0.35))),
                        ],
                      ),
                      const SizedBox(height: 16),
                      BlocBuilder<AuthCubit, AuthState>(
                        builder: (context, state) {
                          final isLoading = state is AuthLoading;

                          return OutlinedButton(
                            onPressed: isLoading ? null : _submitGoogle,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: AppTheme.cardColor,
                              foregroundColor: AppTheme.textPrimary,
                              side: BorderSide(color: AppTheme.borderColor),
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
                                  l10n.continueWithGoogle,
                                  style: Theme.of(context).textTheme.labelLarge
                                      ?.copyWith(
                                        color: AppTheme.textPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                    if (!_isLogin && hasLegalPages) ...[
                      const SizedBox(height: 16),
                      const RegisterAgreement(),
                    ],
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () => setState(() => _isLogin = !_isLogin),
                      child: Text(
                        _isLogin
                            ? l10n.noAccountYetRegister
                            : l10n.alreadyHaveAccountLogin,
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
