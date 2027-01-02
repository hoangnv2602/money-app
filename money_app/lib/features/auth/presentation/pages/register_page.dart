import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/widgets/form_save_bar.dart';
import '../../../../core/widgets/legal_links.dart';
import '../cubit/auth_cubit.dart';
import 'verify_email_page.dart';
import '../../../../core/utils/app_log.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/utils/category_icon_set.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  late final AuthCubit _authCubit;

  @override
  void initState() {
    super.initState();
    _authCubit = sl<AuthCubit>();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _authCubit.close();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      await VerifyEmailPage.register(
        context,
        _authCubit,
        email: _emailController.text,
        password: _passwordController.text,
        name: _nameController.text,
      );
    } catch (e) {
      if (mounted) {
        AppLog.error('Lỗi: ${AppException.from(e).message}');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocProvider<AuthCubit>.value(
      value: _authCubit,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.registerTitle),
        ),
        body: BlocListener<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state is AuthAuthenticated) {
              context.go('/main');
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
                  const SizedBox(height: 24),
                  FormCard(children: [FormTextField(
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
                  FormTextField(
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
                    controller: _passwordController,
                    icon: AppIcon.lock,
                      label: l10n.password,
                    isPassword: true,
                    textInputAction: TextInputAction.next,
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
                  const FormDivider(),
                  FormTextField(
                    controller: _confirmPasswordController,
                    icon: AppIcon.lock,
                      label: l10n.confirmPassword,
                    isPassword: true,
                    textInputAction: TextInputAction.done,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return l10n.pleaseConfirmPassword;
                      }
                      if (value != _passwordController.text) {
                        return l10n.passwordsDoNotMatch;
                      }
                      return null;
                    },
                  ),]),
                  const SizedBox(height: 32),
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
                            : Text(l10n.createAccount),
                      );
                    },
                  ),
                  if (hasLegalPages) ...[
                    const SizedBox(height: 16),
                    const RegisterAgreement(),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
