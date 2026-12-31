import '../../../../core/finance/finance_service.dart';
import '../../../../core/settings/month_start_cubit.dart';
import '../../../../core/utils/calendar_date.dart';
import '../../../../core/utils/money.dart';
import '../../../category/data/datasources/category_local_datasource.dart';
import '../../../transaction/data/datasources/transaction_local_datasource.dart';
import '../../../transaction/domain/entities/transaction.dart';
import '../../../wallet/data/datasources/wallet_local_datasource.dart';
import '../../domain/entities/home_overview.dart';

/// Số liệu tổng quan tính từ dữ liệu trong máy, dùng khi không tới được server.
///
/// Cách tính phải khớp `TransactionService.GetOverviewAsync` và
/// `WalletService.GetSummaryAsync` bên API: lệch là mất mạng một cái số nhảy sang số khác.
class HomeLocalDataSource {
  static const _topSpendingCount = 5;
  static const _recentCount = 10;

  final FinanceService _finance;
  final WalletLocalDataSource _wallets;
  final TransactionLocalDataSource _transactions;
  final CategoryLocalDataSource _categories;
  final DateTime Function() _clock;

  HomeLocalDataSource(
    this._finance,
    this._wallets,
    this._transactions,
    this._categories, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// Null khi máy chưa có dữ liệu: hiện toàn số 0 thì người dùng tưởng mất hết tiền.
  Future<HomeOverview?> getOverview({int? month, int? year}) async {
    final wallets = (await _wallets.getWallets()).where((w) => !w.isShared).toList();
    if (wallets.isEmpty) return null;

    final now = _clock().toLocal();
    final current = MonthStart.of(now);
    final start = DateTime(year ?? current.year, month ?? current.month, MonthStart.day);
    final currency = await _finance.resolveCurrency(null);

    // Khoản ghi trước cho những ngày tới chưa tính là đã thu/đã chi.
    final monthEnd = _lastSecondOf(start);
    final end = monthEnd.isAfter(now) ? now : monthEnd;
    final previousStart = DateTime(start.year, start.month - 1, start.day);

    final sums = await _finance.totals(currency: currency, start: start, end: end);
    final previous = await _finance.totals(
        currency: currency, start: previousStart, end: _lastSecondOf(previousStart));
    final income = Money.fromStorage(sums.income);
    final expense = Money.fromStorage(sums.expense);
    final previousExpense = Money.fromStorage(previous.expense);

    final categories = {for (final c in await _categories.getCategories()) c.id: c};
    final currencies = await _finance.walletCurrencies();
    final past = await _transactions.getTransactions(endDate: now);

    final byCategory = <String, double>{};
    for (final tx in past) {
      final categoryId = tx.categoryId;
      if (categoryId == null ||
          tx.excludeFromReport ||
          (tx.type != TransactionType.expense && tx.type != TransactionType.debtOut) ||
          currencies[tx.walletId] != currency ||
          tx.transactionDate.isBefore(start) ||
          tx.transactionDate.isAfter(end)) {
        continue;
      }
      // Danh mục con gộp vào danh mục cha, như GetTopSpendingAsync bên API.
      final group = categories[categoryId]?.parentCategoryId ?? categoryId;
      byCategory[group] = (byCategory[group] ?? 0) + tx.amount;
    }
    final top = byCategory.entries.where((e) => categories.containsKey(e.key)).toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final elapsedDays =
        CalendarDate.daysBetween(start, start == current ? now : monthEnd) + 1;

    final balances = await _finance.allWalletBalances();
    final active = wallets.where((w) => w.isActive).toList();
    final totals = <String, (double, int)>{};
    for (final wallet in active.where((w) => !w.excludeFromTotal)) {
      final (total, count) = totals[wallet.currency] ?? (0, 0);
      totals[wallet.currency] = (total + (balances[wallet.id] ?? 0), count + 1);
    }

    return HomeOverview(
      month: start.month,
      year: start.year,
      currency: currency,
      totalIncome: income,
      totalExpense: expense,
      netAmount: income - expense,
      previousMonthExpense: previousExpense,
      averageDailyExpense: expense / elapsedDays,
      topSpending: [
        for (final entry in top.take(_topSpendingCount))
          CategorySpending(
            categoryId: entry.key,
            categoryName: categories[entry.key]!.name,
            icon: categories[entry.key]!.icon,
            color: categories[entry.key]!.color,
            amount: entry.value,
            percent: entry.value / expense * 100,
          ),
      ],
      recentTransactions: past.take(_recentCount).toList(),
      balances: [
        for (final MapEntry(key: code, value: (total, count)) in totals.entries)
          CurrencyTotal(currency: code, total: total, walletCount: count),
      ]..sort((a, b) => a.walletCount != b.walletCount
          ? b.walletCount.compareTo(a.walletCount)
          : a.currency.compareTo(b.currency)),
      excludedWalletCount: active.where((w) => w.excludeFromTotal).length,
    );
  }

  static DateTime _lastSecondOf(DateTime monthStart) =>
      DateTime(monthStart.year, monthStart.month + 1, monthStart.day).subtract(const Duration(seconds: 1));
}
