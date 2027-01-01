import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../core/widgets/full_screen_sheet.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../core/widgets/option_menu.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../transaction/presentation/pages/add_transaction_page.dart';
import '../../domain/entities/recurring_transaction.dart';
import '../../domain/requests/update_recurring_transaction_request.dart';
import '../bill_labels.dart';
import '../cubit/recurring_transaction_cubit.dart';
import 'recurring_transaction_form_page.dart';
import '../../../../core/locale/system_names.dart';

/// Hoá đơn chờ trả. Khác giao dịch định kỳ ở chỗ không tự ghi vào sổ: tới hạn thì nhắc, bấm Trả
/// mới thành khoản chi.
class BillListPage extends StatefulWidget {
  const BillListPage({super.key});

  @override
  State<BillListPage> createState() => _BillListPageState();
}

class _BillListPageState extends State<BillListPage> {
  static const _soonDays = 7;

  final _cubit = sl<RecurringTransactionCubit>()..loadRecurringTransactions();

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _openForm([RecurringTransaction? bill]) async {
    await showFullScreenSheet<void>(
      context: context,
      builder: (_) => RecurringTransactionFormPage(
        recurringTransaction: bill,
        isBill: true,
      ),
    );
    if (mounted) await _cubit.loadRecurringTransactions();
  }

  Future<void> _pay(RecurringTransaction bill) async {
    final paid = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTransactionSheet(bill: bill),
    );
    if (paid == true && mounted) await _cubit.billPaid(bill);
  }

  Future<void> _update(
    RecurringTransaction bill,
    UpdateRecurringTransactionRequest request,
  ) async {
    try {
      await _cubit.updateRecurringTransaction(bill.id, request);
    } catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          content: Text(l10n.billActionFailed(AppException.from(e).message)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.close),
            ),
          ],
        ),
      );
    }
  }

  Future<bool> _confirm(String title, String message, String action) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              action,
              style: const TextStyle(color: AppTheme.errorColor),
            ),
          ),
        ],
      ),
    );
    return confirmed == true && mounted;
  }

  Future<void> _skip(RecurringTransaction bill) async {
    final l10n = AppLocalizations.of(context)!;
    final date = AppDateFormat.date(bill.nextOccurrence.toLocal());
    if (await _confirm(
      l10n.billSkipTitle(date),
      l10n.billSkipMessage,
      l10n.billSkip,
    )) {
      await _update(
        bill,
        UpdateRecurringTransactionRequest(skipDueDate: bill.nextOccurrence),
      );
    }
  }

  Future<void> _delete(RecurringTransaction bill) async {
    final l10n = AppLocalizations.of(context)!;
    if (await _confirm(
      l10n.billDeleteTitle,
      l10n.billDeleteMessage(bill.description),
      l10n.delete,
    )) {
      await _cubit.deleteRecurringTransaction(bill.id);
    }
  }

  List<MenuOption> _options(AppLocalizations l10n, RecurringTransaction bill) =>
      [
        if (bill.isActive)
          MenuOption(
            icon: Icons.skip_next_outlined,
            label: l10n.billSkip,
            onTap: () => _skip(bill),
          ),
        MenuOption(
          icon: Icons.edit_outlined,
          label: l10n.billEdit,
          onTap: () => _openForm(bill),
        ),
        MenuOption(
          icon: bill.isActive ? Icons.check_circle_outline : Icons.replay,
          label: bill.isActive ? l10n.billFinish : l10n.billResume,
          onTap: () => _update(
            bill,
            UpdateRecurringTransactionRequest(isActive: !bill.isActive),
          ),
        ),
        MenuOption(
          icon: Icons.delete_outline,
          label: l10n.delete,
          onTap: () => _delete(bill),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.cardColor,
        elevation: 0,
        title: Text(
          l10n.bills,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: Text(l10n.billAdd),
      ),
      body: BlocBuilder<RecurringTransactionCubit, RecurringTransactionState>(
        bloc: _cubit,
        builder: (context, state) => switch (state) {
          RecurringTransactionLoaded(:final recurringTransactions) =>
            _buildList(
              l10n,
              recurringTransactions.where((r) => r.isBill).toList(),
            ),
          RecurringTransactionError(:final message) => _buildMessage(
            icon: Icons.cloud_off,
            title: l10n.couldNotLoadList,
            detail: message,
            action: OutlinedButton(
              onPressed: _cubit.loadRecurringTransactions,
              child: Text(l10n.retry),
            ),
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }

  Widget _buildMessage({
    required IconData icon,
    required String title,
    required String detail,
    Widget? action,
  }) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: AppTheme.textSecondary),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            detail,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textSecondary),
          ),
          if (action != null) ...[const SizedBox(height: 16), action],
        ],
      ),
    ),
  );

  Widget _buildList(AppLocalizations l10n, List<RecurringTransaction> bills) {
    if (bills.isEmpty) {
      return _buildMessage(
        icon: Icons.receipt_long_outlined,
        title: l10n.billEmpty,
        detail: l10n.billExplanation,
      );
    }

    final now = DateTime.now();
    final active = bills.where((b) => b.isActive).toList();
    final groups = [
      (l10n.billOverdue, active.where((b) => b.daysUntilDue(now) < 0)),
      (
        l10n.billDueSoon,
        active.where(
          (b) => b.daysUntilDue(now) >= 0 && b.daysUntilDue(now) <= _soonDays,
        ),
      ),
      (l10n.billLater, active.where((b) => b.daysUntilDue(now) > _soonDays)),
      (l10n.billFinished, bills.where((b) => !b.isActive)),
    ];

    return RefreshIndicator(
      onRefresh: _cubit.loadRecurringTransactions,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        // Chừa chỗ cho nút Thêm, không thì nó che dòng cuối.
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        children: [
          for (final (title, group) in groups)
            if (group.isNotEmpty) ...[
              _buildHeader(l10n.sectionCount(title, group.length), group),
              for (final bill in group) _buildTile(l10n, bill, now),
              const SizedBox(height: 8),
            ],
        ],
      ),
    );
  }

  /// Tổng đúng bằng các dòng bên dưới, tách theo loại tiền.
  Widget _buildHeader(String title, Iterable<RecurringTransaction> group) {
    final totals = <String, double>{};
    for (final bill in group.where((b) => b.isActive)) {
      totals.update(
        bill.walletCurrency,
        (v) => v + bill.amount,
        ifAbsent: () => bill.amount,
      );
    }
    final style = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: AppTheme.textSecondary,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(title, style: style)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final MapEntry(:key, :value) in totals.entries)
                MoneyText(
                  AppMoneyFormat.currency(value, key),
                  style: style,
                  maxShare: 0.5,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTile(
    AppLocalizations l10n,
    RecurringTransaction bill,
    DateTime now,
  ) {
    final days = bill.daysUntilDue(now);
    final secondary = TextStyle(fontSize: 12, color: AppTheme.textSecondary);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openForm(bill),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 4, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bill.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      MoneyText(
                        AppMoneyFormat.currency(
                          bill.amount,
                          bill.walletCurrency,
                        ),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (bill.isActive)
                        Text(
                          l10n.billDueOn(
                            AppDateFormat.date(bill.nextOccurrence.toLocal()),
                            billWhen(l10n, days),
                          ),
                          style: days < 0
                              ? secondary.copyWith(color: AppTheme.errorColor)
                              : secondary,
                        ),
                      Text(
                        [
                          bill.frequency.label,
                          if (bill.categoryName case final name?) systemName(name),
                          bill.walletName,
                        ].nonNulls.join(' • '),
                        style: secondary,
                      ),
                      if (bill.lastRunDate case final last?)
                        Text(
                          l10n.billLastPaid(AppDateFormat.date(last.toLocal())),
                          style: secondary,
                        ),
                    ],
                  ),
                ),
                if (bill.isActive)
                  FilledButton(
                    onPressed: () => _pay(bill),
                    child: Text(l10n.billPay),
                  ),
                OptionMenuButton(options: () => _options(l10n, bill)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
