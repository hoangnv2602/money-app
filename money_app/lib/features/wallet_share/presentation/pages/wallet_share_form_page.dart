import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/pages/verify_email_page.dart';
import '../../domain/entities/wallet_share.dart';
import '../../domain/requests/create_wallet_share_request.dart';
import '../cubit/wallet_share_cubit.dart';
import 'wallet_share_page.dart';

/// Mời một người vào ví bằng email.
class WalletShareFormPage extends StatefulWidget {
  const WalletShareFormPage({super.key});

  @override
  State<WalletShareFormPage> createState() => _WalletShareFormPageState();
}

class _WalletShareFormPageState extends State<WalletShareFormPage> {
  final _emailController = TextEditingController();

  /// Mặc định là quyền ít nhất: cho nhầm quyền ghi thì tệ hơn cho nhầm quyền xem.
  WalletSharePermission _permission = WalletSharePermission.view;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  bool get _canSend => !_sending && _emailController.text.trim().contains('@');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(l10n.inviteByEmail),
        backgroundColor: AppTheme.backgroundColor,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FormCard(children: [
            FormTextField(
              icon: Icons.mail_outline,
              controller: _emailController,
              hintText: l10n.inviteEmailHint,
              keyboardType: TextInputType.emailAddress,
              onChanged: (_) => setState(() => _error = null),
            ),
          ]),
          if (_error case final message?)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
              child: Text(message, style: const TextStyle(color: AppTheme.errorColor)),
            ),
          const SizedBox(height: 16),
          FormCard(children: [
            _buildPermission(
                l10n, WalletSharePermission.view, l10n.permissionViewDescription),
            const FormDivider(),
            _buildPermission(
                l10n, WalletSharePermission.write, l10n.permissionWriteDescription),
          ]),
          const SizedBox(height: 16),
          Text(
            l10n.inviteExplanation,
            style: TextStyle(fontSize: 13, height: 1.4, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _canSend ? _send : null,
            child: _sending
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.sendInvitation),
          ),
        ],
      ),
    );
  }

  Widget _buildPermission(
      AppLocalizations l10n, WalletSharePermission permission, String description) {
    final selected = permission == _permission;

    return Semantics(
      selected: selected,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _permission = permission),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sharePermissionLabel(l10n, permission),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                selected ? Icons.check_circle : Icons.circle_outlined,
                color: selected ? AppTheme.primaryColor : AppTheme.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _send() async {
    final navigator = Navigator.of(context);
    setState(() {
      _sending = true;
      _error = null;
    });

    try {
      await context.read<WalletShareCubit>().invite(
            CreateWalletShareRequest(email: _emailController.text, permission: _permission),
          );
      if (mounted) navigator.pop();
    } catch (e) {
      if (!mounted) return;
      final error = AppException.from(e);
      setState(() {
        _sending = false;
        _error = error.message;
      });

      // Xác minh xong thì gửi luôn lời mời vừa soạn, khỏi bắt bấm lại.
      if (error.isEmailNotVerified && await VerifyEmailPage.open(context) && mounted) {
        await _send();
      }
    }
  }
}
