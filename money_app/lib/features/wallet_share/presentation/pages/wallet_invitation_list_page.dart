import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/pages/verify_email_page.dart';
import '../../domain/entities/wallet_invitation.dart';
import '../cubit/wallet_invitation_cubit.dart';
import 'wallet_share_page.dart';

/// Lời mời dùng chung ví gửi tới mình. Chưa bấm Đồng ý thì không có gì xảy ra.
class WalletInvitationListPage extends StatefulWidget {
  const WalletInvitationListPage({super.key});

  @override
  State<WalletInvitationListPage> createState() => _WalletInvitationListPageState();
}

class _WalletInvitationListPageState extends State<WalletInvitationListPage> {
  final _cubit = sl<WalletInvitationCubit>();

  @override
  void initState() {
    super.initState();
    _cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(l10n.walletInvitations),
        backgroundColor: AppTheme.cardColor,
      ),
      body: BlocBuilder<WalletInvitationCubit, WalletInvitationState>(
        bloc: _cubit,
        builder: (context, state) => switch (state) {
          WalletInvitationLoaded() => _buildLoaded(l10n, state),
          WalletInvitationError(needsEmailVerification: true) => _buildMessage(
              icon: Icons.mark_email_unread_outlined,
              title: l10n.verifyEmailToSeeInvitations,
              hint: l10n.verifyEmailReason,
              action: FilledButton(onPressed: _verifyEmail, child: Text(l10n.verifyEmail)),
            ),
          WalletInvitationError(:final message) => _buildMessage(
              icon: Icons.cloud_off,
              title: message,
              action: OutlinedButton(onPressed: _cubit.load, child: Text(l10n.retry)),
            ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }

  Future<void> _verifyEmail() async {
    if (await VerifyEmailPage.open(context)) await _cubit.start();
  }

  Widget _buildLoaded(AppLocalizations l10n, WalletInvitationLoaded state) {
    return RefreshIndicator(
      onRefresh: _cubit.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          if (state.actionError case final message?) ...[
            Text(message, style: const TextStyle(color: AppTheme.errorColor)),
            const SizedBox(height: 12),
          ],
          if (state.invitations.isEmpty)
            _buildMessage(
              icon: Icons.mark_email_read_outlined,
              title: l10n.noInvitationsTitle,
              hint: l10n.noInvitationsHint,
            )
          else
            for (final invitation in state.invitations) ...[
              _buildInvitation(l10n, invitation, state.answering),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }

  Widget _buildInvitation(
      AppLocalizations l10n, WalletInvitation invitation, String? answering) {
    final busy = answering != null;

    return FormCard(children: [
      Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const LeadingIconChip(icon: Icons.group_outlined),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        invitation.walletName,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.invitedBy(invitation.ownerName, invitation.ownerEmail),
                        style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        sharePermissionLabel(l10n, invitation.permission),
                        style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: busy ? null : () => _cubit.decline(invitation.id),
                    child: Text(l10n.declineInvitation),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: busy ? null : () => _cubit.accept(invitation.id),
                    child: answering == invitation.id
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.acceptInvitation),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ]);
  }

  Widget _buildMessage({
    required IconData icon,
    required String title,
    String? hint,
    Widget? action,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 64),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppTheme.textSecondary),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
            ),
            if (hint != null) ...[
              const SizedBox(height: 4),
              Text(
                hint,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 16), action],
          ],
        ),
      ),
    );
  }
}
