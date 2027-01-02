import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/auth/google_sign_in_config.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/widgets/form_save_bar.dart';
import '../../../../core/widgets/google_logo.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../subscription/domain/repositories/subscription_repository.dart';
import '../cubit/auth_cubit.dart';
import '../../../../core/utils/category_icon_set.dart';

/// Xoá vĩnh viễn tài khoản. Xong thì [AuthCubit] về trạng thái chưa đăng nhập và màn Tài
/// khoản đưa app ra màn đăng nhập, trang này không tự đóng.
class DeleteAccountPage extends StatefulWidget {
  const DeleteAccountPage({super.key});

  @override
  State<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

class _DeleteAccountPageState extends State<DeleteAccountPage> {
  final _passwordController = TextEditingController();
  bool _deleting = false;
  String? _error;

  /// Google vẫn thu tiền gói dù tài khoản ở đây không còn.
  bool _hasGooglePlayPlan = false;

  @override
  void initState() {
    super.initState();
    _checkPlan();
  }

  Future<void> _checkPlan() async {
    final plan = await sl<SubscriptionRepository>().getSubscription();
    if (mounted) setState(() => _hasGooglePlayPlan = plan?.isFromGooglePlay ?? false);
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _delete(Future<void> Function(AuthCubit cubit) action) async {
    final cubit = context.read<AuthCubit>();
    if (!await _confirm() || !mounted) return;

    setState(() {
      _deleting = true;
      _error = null;
    });

    try {
      await action(cubit);
    } catch (e) {
      if (mounted) setState(() => _error = AppException.from(e).message);
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  Future<bool> _confirm() async {
    final l10n = AppLocalizations.of(context)!;

    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.deleteAccountConfirmTitle),
            content: Text(l10n.deleteAccountConfirmMessage),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(
                  l10n.deleteForever,
                  style: TextStyle(color: AppTheme.errorColor),
                ),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.deleteAccount)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.errorColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.deleteAccountWarningTitle,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.errorColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.deleteAccountWarning,
                  style: TextStyle(fontSize: 14, height: 1.5, color: AppTheme.textPrimary),
                ),
                if (_hasGooglePlayPlan) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.deleteAccountKeepsPlan,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          FormCard(
            children: [
              FormTextField(
                icon: AppIcon.lock,
                label: l10n.password,
                controller: _passwordController,
                hintText: l10n.deleteAccountPasswordHint,
                isPassword: true,
                onChanged: (_) => setState(() => _error = null),
              ),
            ],
          ),
          if (_error != null) FormErrorBox(_error!),
          if (canSignInWithGoogle) ...[
            const SizedBox(height: 16),
            Text(
              l10n.deleteAccountGoogleHint,
              style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed:
                  _deleting ? null : () => _delete((c) => c.deleteAccountWithGoogle()),
              icon: const GoogleLogo(size: 18),
              label: Text(l10n.confirmWithGoogle),
            ),
          ],
        ],
      ),
      bottomNavigationBar: FormSaveBar(
        label: l10n.deleteForever,
        color: AppTheme.errorColor,
        saving: _deleting,
        onPressed: _passwordController.text.isEmpty
            ? null
            : () => _delete((c) => c.deleteAccount(_passwordController.text)),
      ),
    );
  }
}
