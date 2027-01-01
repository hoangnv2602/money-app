import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_date_format.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/full_screen_sheet.dart';
import '../../../../core/widgets/status_view.dart';
import '../../domain/entities/recurring_transaction.dart';
import '../cubit/recurring_transaction_cubit.dart';
import 'recurring_transaction_form_page.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../core/locale/system_names.dart';

/// Danh sách quy tắc sinh giao dịch định kỳ của người dùng.
///
/// Quy tắc chỉ mô tả "khi nào sinh cái gì" — giao dịch thật do job nền ở server tạo ra
/// khi tới hạn, nên ở đây chỉ quản lý quy tắc, không phải giao dịch.
class RecurringTransactionListPage extends StatefulWidget {
  const RecurringTransactionListPage({super.key});

  @override
  State<RecurringTransactionListPage> createState() => _RecurringListPageState();
}

class _RecurringListPageState extends State<RecurringTransactionListPage> {
  late final RecurringTransactionCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = sl<RecurringTransactionCubit>()..loadRecurringTransactions();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _reload() => _cubit.loadRecurringTransactions();

  Future<void> _openForm([RecurringTransaction? item]) async {
    await showFullScreenSheet(
      context: context,
      builder: (_) => RecurringTransactionFormPage(recurringTransaction: item),
    );
    if (mounted) await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocProvider<RecurringTransactionCubit>.value(
      value: _cubit,
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          title: Text(l10n.recurringTransactionTitle),
        ),
        body: BlocBuilder<RecurringTransactionCubit, RecurringTransactionState>(
          builder: (context, state) {
            if (state is RecurringTransactionLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is RecurringTransactionError) {
              return LoadError(title: l10n.couldNotLoadList, onRetry: _reload);
            }

            final items =
                state is RecurringTransactionLoaded
                    ? state.recurringTransactions.where((r) => !r.isBill).toList()
                    : const <RecurringTransaction>[];

            if (items.isEmpty) return _buildEmptyState(l10n);

            return RefreshIndicator(
              onRefresh: _reload,
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                // Chừa chỗ cho nút nổi, không thì nó đè lên dòng cuối.
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) => _buildItem(l10n, items[index]),
              ),
            );
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openForm(),
          icon: const Icon(Icons.add),
          label: Text(l10n.addRule),
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) => EmptyState(
        icon: Icons.repeat,
        title: l10n.noRecurringTransactionsYet,
        message: l10n.recurringTransactionExplanation,
      );

  Widget _buildItem(AppLocalizations l10n, RecurringTransaction item) {
    final isIncome = item.transactionType == 1;

    // Material chứ không phải Container: nền của Container che mất hiệu ứng khi bấm.
    return Material(
      color: AppTheme.cardColor,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Opacity(
        // Quy tắc đã tắt vẫn hiện nhưng làm mờ, để người dùng biết nó không còn chạy.
        opacity: item.isActive ? 1 : 0.55,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: (isIncome ? AppTheme.successColor : AppTheme.primaryColor)
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.repeat,
              color: isIncome ? AppTheme.successColor : AppTheme.primaryColor,
              size: 20,
            ),
          ),
          title: NameAndMoney(
            name: Text(
              item.description,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            money: MoneyText(
              AppMoneyFormat.signed(item.amount, item.walletCurrency, positive: isIncome),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: isIncome ? AppTheme.successColor : AppTheme.errorColor,
              ),
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 2),
              Text(
                [
                  item.frequencyLabel,
                  if (item.categoryName case final name?) systemName(name),
                  if (item.walletName != null) item.walletName!,
                ].join(' • '),
                style: const TextStyle(fontSize: 12),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.isActive
                          ? l10n.nextOccurrence(AppDateFormat.date(item.nextOccurrence))
                          : l10n.paused,
                      style: TextStyle(
                        fontSize: 12,
                        color: item.isActive ? AppTheme.primaryColor : AppTheme.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.holdToDelete,
                    style: TextStyle(fontSize: 10, color: AppTheme.textSecondary),
                  ),
                ],
              ),
            ],
          ),
          onTap: () => _openForm(item),
          onLongPress: () => _confirmDelete(item),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(RecurringTransaction item) async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteRuleTitle),
        content: Text(l10n.deleteRuleConfirmMessage(item.description)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.delete, style: const TextStyle(color: AppTheme.errorColor)),
          ),
        ],
      ),
    );

    if (confirmed == true) await _cubit.deleteRecurringTransaction(item.id);
  }
}
