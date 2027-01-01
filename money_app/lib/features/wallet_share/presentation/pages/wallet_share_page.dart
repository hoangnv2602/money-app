import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/widgets/full_screen_sheet.dart';
import '../../../../core/widgets/option_menu.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../wallet/domain/entities/wallet.dart';
import '../../domain/entities/wallet_share.dart';
import '../../domain/repositories/wallet_share_repository.dart';
import '../cubit/wallet_share_cubit.dart';
import 'wallet_share_form_page.dart';

/// Chủ ví xem ai đang dùng chung ví, mời thêm, đổi quyền hoặc gỡ người.
class WalletSharePage extends StatelessWidget {
  final Wallet wallet;

  const WalletSharePage({super.key, required this.wallet});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => WalletShareCubit(sl<WalletShareRepository>(), wallet.id)..load(),
      child: _WalletShareContent(wallet: wallet),
    );
  }
}

class _WalletShareContent extends StatelessWidget {
  final Wallet wallet;

  const _WalletShareContent({required this.wallet});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(l10n.shareWallet),
        backgroundColor: AppTheme.cardColor,
      ),
      body: BlocBuilder<WalletShareCubit, WalletShareState>(
        builder: (context, state) => switch (state) {
          WalletShareLoaded() => _buildLoaded(context, l10n, state),
          WalletShareError(:final message) => _buildError(context, l10n, message),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: BlocBuilder<WalletShareCubit, WalletShareState>(
            builder: (context, state) => FilledButton.icon(
              onPressed: state is WalletShareLoaded ? () => _openForm(context) : null,
              icon: const Icon(Icons.person_add_alt_1_outlined),
              label: Text(l10n.inviteByEmail),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoaded(BuildContext context, AppLocalizations l10n, WalletShareLoaded state) {
    return RefreshIndicator(
      onRefresh: () => context.read<WalletShareCubit>().load(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            wallet.name,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.shareWalletExplanation,
            style: TextStyle(fontSize: 13, height: 1.4, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 16),
          if (state.actionError case final message?) ...[
            Text(message, style: const TextStyle(color: AppTheme.errorColor)),
            const SizedBox(height: 12),
          ],
          if (state.shares.isEmpty)
            _buildEmpty(l10n)
          else
            FormCard(children: [
              for (final (index, share) in state.shares.indexed) ...[
                if (index > 0) const FormDivider(),
                _buildPerson(context, l10n, share),
              ],
            ]),
        ],
      ),
    );
  }

  Widget _buildPerson(BuildContext context, AppLocalizations l10n, WalletShare share) {
    final cubit = context.read<WalletShareCubit>();
    final small = TextStyle(fontSize: 12, color: AppTheme.textSecondary);

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 4, 12),
      child: Row(
        children: [
          LeadingIconChip(
            icon: share.isAccepted ? Icons.person_outline : Icons.schedule,
            color: share.isAccepted ? null : AppTheme.warningColor,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  share.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                if (share.displayName != share.email)
                  Text(share.email, maxLines: 1, overflow: TextOverflow.ellipsis, style: small),
                const SizedBox(height: 2),
                Text(
                  share.isAccepted
                      ? sharePermissionLabel(l10n, share.permission)
                      : '${sharePermissionLabel(l10n, share.permission)} • ${l10n.shareWaiting}',
                  style: small,
                ),
              ],
            ),
          ),
          OptionMenuButton(
            options: () => [
              for (final permission in WalletSharePermission.values)
                if (permission != share.permission)
                  MenuOption(
                    icon: permission == WalletSharePermission.view
                        ? Icons.visibility_outlined
                        : Icons.edit_outlined,
                    label: l10n.changePermissionTo(
                        sharePermissionLabel(l10n, permission).toLowerCase()),
                    onTap: () => cubit.updatePermission(share.id, permission),
                  ),
              MenuOption(
                icon: Icons.person_remove_outlined,
                label: share.isAccepted ? l10n.removeMember : l10n.cancelInvitation,
                onTap: () => _confirmRemove(context, l10n, share),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(Icons.group_add_outlined, size: 56, color: AppTheme.textSecondary),
          const SizedBox(height: 12),
          Text(
            l10n.shareEmptyTitle,
            style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.shareEmptyHint,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, AppLocalizations l10n, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => context.read<WalletShareCubit>().load(),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openForm(BuildContext context) {
    // Sheet nằm ngoài cây widget của trang này nên phải mang cubit theo.
    final cubit = context.read<WalletShareCubit>();
    return showFullScreenSheet<void>(
      context: context,
      builder: (_) => BlocProvider.value(value: cubit, child: const WalletShareFormPage()),
    );
  }

  Future<void> _confirmRemove(
      BuildContext context, AppLocalizations l10n, WalletShare share) async {
    final cubit = context.read<WalletShareCubit>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(share.isAccepted ? l10n.removeMember : l10n.cancelInvitation),
        content: Text(share.isAccepted
            ? l10n.removeMemberMessage(share.displayName)
            : l10n.cancelInvitationMessage(share.email)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.close),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              share.isAccepted ? l10n.removeMember : l10n.cancelInvitation,
              style: const TextStyle(color: AppTheme.errorColor),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) await cubit.remove(share.id);
  }
}

String sharePermissionLabel(AppLocalizations l10n, WalletSharePermission permission) =>
    switch (permission) {
      WalletSharePermission.view => l10n.permissionView,
      WalletSharePermission.write => l10n.permissionWrite,
    };
