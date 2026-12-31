import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/widgets/full_screen_sheet.dart';
import '../../../../core/widgets/note_editor_page.dart';
import '../../../../core/widgets/wallet_picker.dart';
import '../../../transaction/presentation/pages/transfer_page.dart';
import '../../domain/entities/wallet.dart';
import '../../domain/requests/update_wallet_request.dart';
import '../cubit/wallet_cubit.dart';
import 'wallet_categories_page.dart';
import 'wallet_form_page.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../wallet_share/domain/entities/wallet_share.dart';
import '../../../wallet_share/presentation/pages/wallet_share_page.dart';
import '../../../wallet_share/presentation/widgets/leave_wallet.dart';

/// Chi tiết một ví, mở khi bấm vào ví trong danh sách. Đọc lại ví từ [WalletCubit]
/// theo id thay vì giữ nguyên bản đã truyền vào — bản mới thêm sau khi sửa (đi qua
/// [WalletFormPage.edit]) tự về đây nhờ mọi [WalletCubit] cùng nghe chung tín hiệu đổi
/// dữ liệu (xem `localChanges` ở injection.dart).
class WalletDetailPage extends StatelessWidget {
  final String walletId;

  const WalletDetailPage({super.key, required this.walletId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<WalletCubit>()..loadWallets(),
      child: _WalletDetailContent(walletId: walletId),
    );
  }
}

class _WalletDetailContent extends StatelessWidget {
  final String walletId;

  const _WalletDetailContent({required this.walletId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: BlocBuilder<WalletCubit, WalletState>(
          builder: (context, state) {
            if (state is WalletLoading || state is WalletInitial) {
              return const Center(child: CircularProgressIndicator());
            }

            final wallets = state is WalletLoaded ? state.allWallets : const <Wallet>[];
            final index = wallets.indexWhere((w) => w.id == walletId);

            // Ví vừa bị xoá (từ chính màn này hoặc nơi khác) thì đóng lại thay vì hiện
            // trang trống — id không còn khớp bản ghi nào.
            if (index == -1) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (Navigator.canPop(context)) Navigator.pop(context);
              });
              return const SizedBox.shrink();
            }

            final wallet = wallets[index];

            return Column(
              children: [
                _buildHeader(context, wallet),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      if (!wallet.isActive) ...[
                        Text(
                          l10n.archivedWalletNote,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                        ),
                        const SizedBox(height: 12),
                      ],
                      _buildInfoCard(context, wallet),
                      if (wallet.isShared) ...[
                        const SizedBox(height: 24),
                        _buildLeaveButton(context, wallet),
                      ] else ...[
                        const SizedBox(height: 16),
                        _buildToggleCard(context, wallet),
                        const SizedBox(height: 16),
                        _buildActions(context, wallet),
                        const SizedBox(height: 16),
                        _buildArchiveCard(context, wallet),
                        const SizedBox(height: 24),
                        _buildDeleteButton(context, wallet),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Wallet wallet) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildPill(
            label: l10n.close,
            onTap: () => Navigator.pop(context),
          ),
          if (!wallet.isShared)
            _buildPill(
              label: l10n.edit,
              onTap: () => showFullScreenSheet(
                context: context,
                builder: (_) => WalletFormPage.edit(wallet),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPill({required String label, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.subtleColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label, style: TextStyle(color: AppTheme.textPrimary, fontSize: 14)),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, Wallet wallet) {
    final l10n = AppLocalizations.of(context)!;
    final hasNote = wallet.note?.isNotEmpty ?? false;

    return FormCard(children: [
      Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(color: _walletColor(wallet), shape: BoxShape.circle),
              child: Icon(walletTypeIcon(wallet.walletType), color: Colors.white, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                wallet.name,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
      const FormDivider(),
      FormFieldRow(
        icon: Icons.attach_money,
        label: l10n.currencyLabel,
        value: _currencyDisplayName(l10n, wallet.currency),
      ),
      if (wallet.isShared) ...[
        const FormDivider(),
        FormFieldRow(
          icon: Icons.person_outline,
          label: l10n.walletOwnerLabel,
          value: wallet.ownerName ?? '',
        ),
        const FormDivider(),
        FormFieldRow(
          icon: wallet.canWrite ? Icons.edit_outlined : Icons.visibility_outlined,
          label: l10n.yourPermissionLabel,
          value: sharePermissionLabel(
              l10n, WalletSharePermission.fromValue(wallet.sharePermission)),
        ),
      ],
      if (wallet.walletType == WalletType.bank.apiValue) ...[
        const FormDivider(),
        FormFieldRow(
          icon: Icons.account_balance_outlined,
          label: l10n.linkedBank,
          value: (wallet.bankName?.isNotEmpty ?? false) ? wallet.bankName! : l10n.notLinked,
        ),
      ],
      if (wallet.isCredit) ..._buildCreditRows(l10n, wallet),
      const FormDivider(),
      FormFieldRow(
        icon: Icons.notes_outlined,
        label: l10n.note,
        value: hasNote ? wallet.note! : l10n.noNoteYet,
        valueColor: hasNote ? null : AppTheme.textSecondary,
        onTap: wallet.isShared ? null : () => _editNote(context, wallet),
        trailing: hasNote && !wallet.isShared
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () => _clearNote(context, wallet),
                    child: Icon(Icons.close, color: AppTheme.textSecondary, size: 18),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.chevron_right, color: AppTheme.textSecondary),
                ],
              )
            : null,
      ),
    ]);
  }

  List<Widget> _buildCreditRows(AppLocalizations l10n, Wallet wallet) {
    final due = wallet.nextDueDate(DateTime.now());
    String money(double value) => AppMoneyFormat.currency(value, wallet.currency);

    return [
      for (final (icon, label, value, color) in [
        (Icons.credit_score_outlined, l10n.creditLimit, money(wallet.creditLimit ?? 0), null),
        (
          Icons.trending_down,
          l10n.creditOwed,
          money(wallet.owed),
          wallet.owed > 0 ? AppTheme.errorColor : null,
        ),
        (
          Icons.account_balance_wallet_outlined,
          l10n.creditAvailable,
          money(wallet.availableCredit ?? 0),
          null,
        ),
        if (wallet.statementDay case final day?)
          (Icons.receipt_long_outlined, l10n.statementDay, l10n.dayOfEveryMonth(day), null),
        if (due != null) (Icons.event_outlined, l10n.nextDueDate, AppDateFormat.date(due), null),
      ]) ...[
        const FormDivider(),
        FormFieldRow(icon: icon, label: label, value: value, valueColor: color),
      ],
    ];
  }

  Future<void> _editNote(BuildContext context, Wallet wallet) async {
    final cubit = context.read<WalletCubit>();
    final result = await showNoteEditor(context, initialText: wallet.note ?? '');
    if (result != null) await cubit.updateWallet(wallet.id, UpdateWalletRequest(note: result));
  }

  Future<void> _clearNote(BuildContext context, Wallet wallet) {
    return context.read<WalletCubit>().updateWallet(wallet.id, const UpdateWalletRequest(note: ''));
  }

  Widget _buildToggleCard(BuildContext context, Wallet wallet) {
    final l10n = AppLocalizations.of(context)!;

    return FormCard(children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.excludeFromTotal, style: TextStyle(fontSize: 15, color: AppTheme.textPrimary)),
                  const SizedBox(height: 2),
                  Text(
                    l10n.excludeFromTotalHelpText,
                    style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                  ),
                ],
              ),
            ),
            Switch(
              value: wallet.excludeFromTotal,
              activeThumbColor: AppTheme.primaryColor,
              onChanged: (value) => context
                  .read<WalletCubit>()
                  .updateWallet(wallet.id, UpdateWalletRequest(excludeFromTotal: value)),
            ),
          ],
        ),
      ),
    ]);
  }

  Widget _buildActions(BuildContext context, Wallet wallet) {
    final l10n = AppLocalizations.of(context)!;

    final off = wallet.hiddenCategoryIds.length;

    return FormCard(children: [
      if (wallet.isActive) ...[
        FormFieldRow(
          icon: Icons.swap_horiz,
          iconColor: AppTheme.successColor,
          label: l10n.action,
          value: wallet.isCredit ? l10n.payCredit : l10n.transferToAnotherWallet,
          onTap: () => showFullScreenSheet(
            context: context,
            builder: (_) => wallet.isCredit
                ? TransferPage(toWalletId: wallet.id)
                : TransferPage(fromWalletId: wallet.id),
          ),
        ),
        const FormDivider(),
        FormFieldRow(
          icon: Icons.category_outlined,
          label: l10n.walletCategories,
          value: off == 0 ? l10n.walletCategoriesAll : l10n.walletCategoriesOff(off),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => WalletCategoriesPage(wallet: wallet)),
          ),
        ),
        const FormDivider(),
      ],
      FormFieldRow(
        icon: Icons.group_add_outlined,
        label: l10n.action,
        value: l10n.shareWallet,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => WalletSharePage(wallet: wallet)),
        ),
      ),
    ]);
  }

  Widget _buildArchiveCard(BuildContext context, Wallet wallet) {
    final l10n = AppLocalizations.of(context)!;

    return FormCard(children: [
      FormFieldRow(
        icon: wallet.isActive ? Icons.archive_outlined : Icons.unarchive_outlined,
        label: l10n.action,
        value: wallet.isActive ? l10n.archiveWallet : l10n.unarchiveWallet,
        onTap: () => _setActive(context, wallet, !wallet.isActive),
      ),
    ]);
  }

  Future<void> _setActive(BuildContext context, Wallet wallet, bool isActive) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<WalletCubit>();

    if (!isActive) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.archiveWalletTitle(wallet.name)),
          content: Text(l10n.archiveWalletMessage),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.archiveWallet)),
          ],
        ),
      );
      if (confirmed != true) return;
    }

    await cubit.updateWallet(wallet.id, UpdateWalletRequest(isActive: isActive));
  }

  /// Rời xong thì ví biến mất khỏi máy và trang này tự đóng, như lúc ví bị xoá.
  Widget _buildLeaveButton(BuildContext context, Wallet wallet) {
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: () => confirmLeaveWallet(context, wallet),
        child: Text(
          AppLocalizations.of(context)!.leaveWallet,
          style: const TextStyle(color: AppTheme.errorColor, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildDeleteButton(BuildContext context, Wallet wallet) {
    final l10n = AppLocalizations.of(context)!;

    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: () => _confirmDelete(context, wallet),
        child: Text(l10n.deleteWallet, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Wallet wallet) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<WalletCubit>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteWalletTitle(wallet.name)),
        content: Text(l10n.deleteWalletMessage),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await cubit.deleteWallet(wallet.id);
      if (context.mounted) Navigator.pop(context);
    }
  }

  Color _walletColor(Wallet wallet) {
    try {
      return Color(int.parse(wallet.color.replaceFirst('#', '0xFF')));
    } catch (_) {
      return AppTheme.primaryColor;
    }
  }

  String _currencyDisplayName(AppLocalizations l10n, String currency) => switch (currency) {
        'VND' => l10n.currencyVnd,
        'USD' => l10n.currencyUsd,
        'EUR' => l10n.currencyEur,
        _ => currency,
      };
}
