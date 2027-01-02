import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/utils/app_log.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../core/widgets/option_menu.dart';
import '../../../../core/widgets/soft_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../wallet/domain/repositories/wallet_repository.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../pages/add_transaction_page.dart';
import '../pages/transaction_detail_page.dart';
import 'duplicate_sheet.dart';
import 'transaction_day_card.dart';

/// Các việc làm được với một giao dịch, dùng chung cho màn chi tiết và menu nhấn giữ.
extension TransactionPermissions on Transaction {
  /// Chuyển tiền sửa không được: nó là hai bản ghi đối ứng, sửa một vế là hai ví lệch nhau.
  /// Muốn đổi thì xoá rồi chuyển lại.
  bool get canOpenEdit => !isTransfer && canEdit;

  bool get canDuplicate => !isTransfer;
}

/// Trả về true khi đã lưu.
Future<bool> editTransaction(BuildContext context, Transaction transaction) =>
    _openForm(context, AddTransactionSheet(existing: transaction));

Future<bool> _openForm(BuildContext context, AddTransactionSheet form) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      showDragHandle: false,
      builder: (_) => form,
    ) ??
    false;

/// [created] chỉ có khi sao chép nhanh; ghi qua form thì không biết bản ghi mới.
Future<({bool saved, Transaction? created})> duplicateTransaction(
  BuildContext context,
  Transaction transaction,
) async {
  const cancelled = (saved: false, created: null);

  final wallets = await sl<WalletRepository>().getWallets();
  if (!context.mounted) return cancelled;

  Future<({bool saved, Transaction? created})> inForm() async =>
      (saved: await _openForm(context, AddTransactionSheet(template: transaction)), created: null);

  // Ví đã lưu trữ hoặc chỉ được xem thì không ghi thêm vào đó được: mở form để chọn ví khác.
  final wallet = wallets.where((w) => w.id == transaction.walletId).firstOrNull;
  if (wallet == null || !wallet.isActive || !wallet.canWrite || transaction.isAdjustment) {
    return inForm();
  }

  final result = await showDuplicateSheet(context, source: transaction, currency: wallet.currency);
  if (!context.mounted) return cancelled;

  return switch (result) {
    null => cancelled,
    DuplicateEdit() => await inForm(),
    DuplicateSaved(transaction: final created) => (saved: true, created: created),
  };
}

/// Báo đã sao chép xong và hỏi có muốn mở bản mới không.
Future<bool> askToViewDuplicate(BuildContext context, Transaction created) async {
  final l10n = AppLocalizations.of(context)!;

  return await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.duplicateDone),
          content: Text(l10n.duplicateDoneOn(AppDateFormat.date(created.transactionDate))),
          actions: [
            SoftButton(l10n.close, onPressed: () => Navigator.pop(dialogContext, false)),
            SoftButton(
              l10n.viewAction,
              onPressed: () => Navigator.pop(dialogContext, true),
              tone: ButtonTone.primary,
            ),
          ],
        ),
      ) ??
      false;
}

Future<bool> confirmDeleteTransaction(BuildContext context, Transaction transaction) async {
  final l10n = AppLocalizations.of(context)!;

  return await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.deleteTransactionAction),
          content: Text(
            transaction.isTransfer
                // Xoá một vế mà giữ vế kia thì hai ví lệch nhau vĩnh viễn.
                ? l10n.deleteTransferConfirmMessage
                : l10n.deleteTransactionConfirmMessage(transaction.title),
          ),
          actions: [
            SoftButton(l10n.cancel, onPressed: () => Navigator.pop(ctx, false)),
            SoftButton(
              l10n.delete,
              onPressed: () => Navigator.pop(ctx, true),
              tone: ButtonTone.danger,
            ),
          ],
        ),
      ) ??
      false;
}

/// Menu khi nhấn giữ một dòng giao dịch: thẻ xem nhanh và các việc làm được ngay.
///
/// [context] phải là của màn hình chứ không phải của dòng: xoá xong là dòng đó biến mất.
Future<void> showTransactionMenu(
  BuildContext context,
  Transaction transaction, {
  required String currency,
  required Future<void> Function() onChanged,

  /// Null = màn này không có chế độ chọn nhiều.
  VoidCallback? onSelect,
}) {
  final l10n = AppLocalizations.of(context)!;

  Future<void> edit() async {
    if (await editTransaction(context, transaction)) await onChanged();
  }

  Future<void> duplicate() async {
    final (:saved, :created) = await duplicateTransaction(context, transaction);
    if (!saved) return;
    await onChanged();
    if (created == null || !context.mounted) return;
    if (!await askToViewDuplicate(context, created) || !context.mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => TransactionDetailPage(
          transaction: transaction.copiedAs(created),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Future<void> delete() async {
    if (!await confirmDeleteTransaction(context, transaction)) return;
    try {
      await sl<TransactionRepository>().deleteTransaction(transaction.id);
      await onChanged();
      AppLog.info('Đã xoá giao dịch');
    } catch (e) {
      AppLog.error('Không xoá được: $e');
    }
  }

  return showPreviewMenu(
    context,
    preview: _TransactionPreview(transaction, currency),
    options: [
      if (transaction.canOpenEdit)
        MenuOption(icon: Icons.edit_outlined, label: l10n.edit, onTap: edit),
      if (transaction.canDuplicate)
        MenuOption(icon: Icons.copy_all_outlined, label: l10n.duplicate, onTap: duplicate),
      if (onSelect != null && transaction.canEdit)
        MenuOption(
          icon: Icons.checklist,
          label: l10n.selectModeEnterTooltip,
          onTap: onSelect,
        ),
      if (transaction.canEdit)
        MenuOption(
          icon: Icons.delete_outline,
          label: l10n.delete,
          onTap: delete,
          danger: true,
        ),
    ],
  );
}

class _TransactionPreview extends StatelessWidget {
  final Transaction transaction;
  final String currency;

  const _TransactionPreview(this.transaction, this.currency);

  @override
  Widget build(BuildContext context) {
    final tx = transaction;
    final isOutgoing = tx.type.isOutgoing;
    final details = [
      AppDateFormat.weekdayDate(tx.transactionDate, Localizations.localeOf(context).languageCode),
      ?tx.walletName,
      ?tx.subtitle,
    ];

    return AppCard(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TransactionIcon(tx, size: 48),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                MoneyText(
                  AppMoneyFormat.signed(tx.amount, currency, positive: !isOutgoing),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isOutgoing || tx.isTransfer || tx.isAdjustment
                        ? AppTheme.textPrimary
                        : AppTheme.successColor,
                  ),
                ),
                const SizedBox(height: 6),
                for (final detail in details)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      detail,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
