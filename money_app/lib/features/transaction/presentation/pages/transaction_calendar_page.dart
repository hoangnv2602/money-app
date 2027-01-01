import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/finance/balance_history.dart';
import '../../../../core/finance/finance_service.dart';
import '../../../../core/settings/week_start_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../core/utils/money.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../widgets/transaction_day_card.dart';
import 'transaction_detail_page.dart';

/// Lịch tháng: mỗi ô là tiền vào trừ tiền ra của ngày đó, bấm vào thì hiện các khoản của ngày.
class TransactionCalendarPage extends StatefulWidget {
  /// Null = gộp mọi ví của mình.
  final String? walletId;
  final DateTime initialMonth;

  const TransactionCalendarPage({super.key, this.walletId, required this.initialMonth});

  @override
  State<TransactionCalendarPage> createState() => _TransactionCalendarPageState();
}

class _TransactionCalendarPageState extends State<TransactionCalendarPage> {
  late DateTime _month = DateTime(widget.initialMonth.year, widget.initialMonth.month);
  late DateTime _selected;

  Map<DateTime, List<Transaction>>? _byDay;
  Map<String, String> _currencies = const {};
  String _currency = FinanceService.defaultCurrency;
  BalanceHistory? _balances;
  String? _error;

  StreamSubscription<void>? _changes;

  @override
  void initState() {
    super.initState();
    final today = DateUtils.dateOnly(DateTime.now());
    _selected = DateUtils.isSameMonth(today, _month) ? today : _month;
    _load();
    _changes = sl<FinanceService>().watchChanges().listen((_) => _load());
  }

  @override
  void dispose() {
    _changes?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final finance = sl<FinanceService>();
      final currency = await finance.resolveCurrency(widget.walletId);
      final currencies = await finance.walletCurrencies();
      final balances = await finance.balanceHistory(currency: currency, walletId: widget.walletId);
      // Lấy cả lịch sử một lần: đổi tháng là có ngay, không phải chờ từng tháng.
      final transactions =
          await sl<TransactionRepository>().getTransactions(walletId: widget.walletId);
      if (!mounted) return;

      setState(() {
        _currency = currency;
        _currencies = currencies;
        _balances = balances;
        _byDay = {for (final (day, items) in groupByDay(transactions)) day: items};
        _error = null;
      });
    } catch (e) {
      if (mounted && _byDay == null) setState(() => _error = AppException.from(e).message);
    }
  }

  String _currencyOf(Transaction tx) => _currencies[tx.walletId] ?? _currency;

  void _showMonth(int offset) => setState(() {
        _month = DateTime(_month.year, _month.month + offset);
        final today = DateUtils.dateOnly(DateTime.now());
        _selected = DateUtils.isSameMonth(today, _month) ? today : _month;
      });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.cardColor,
        elevation: 0,
        centerTitle: true,
        title: Text(
          l10n.calendarTitle,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
      ),
      body: _buildBody(l10n),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_error case final error?) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(error, style: TextStyle(color: AppTheme.textSecondary)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                setState(() => _error = null);
                _load();
              },
              child: Text(l10n.retry),
            ),
          ],
        ),
      );
    }

    final byDay = _byDay;
    if (byDay == null) return const Center(child: CircularProgressIndicator());

    final items = byDay[_selected] ?? const [];
    final today = DateUtils.dateOnly(DateTime.now());
    final balances = _balances;
    final hasOtherCurrency = byDay.entries
        .where((entry) => DateUtils.isSameMonth(entry.key, _month))
        .any((entry) => entry.value.any((tx) => _currencyOf(tx) != _currency));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildMonth(l10n, byDay, today),
        if (hasOtherCurrency)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.calendarCurrencyNote(_currency),
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            ),
          ),
        const SizedBox(height: 16),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              l10n.calendarDayEmpty,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          )
        else
          TransactionDayCard(
            date: _selected,
            transactions: items,
            currencyOf: _currencyOf,
            subtitleOf: (tx) =>
                transactionSubtitle(l10n, tx, showWallet: widget.walletId == null),
            endBalance: balances == null || _selected.isAfter(today)
                ? null
                : AppMoneyFormat.currency(
                    Money.fromStorage(balances.endOf(_selected)), _currency),
            onTap: (tx) => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => TransactionDetailPage(transaction: tx, onChanged: _load),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMonth(
    AppLocalizations l10n,
    Map<DateTime, List<Transaction>> byDay,
    DateTime today,
  ) {
    final language = Localizations.localeOf(context).languageCode;
    final firstWeekday = sl<WeekStartCubit>().state.isoWeekday;
    final blanks = (_month.weekday - firstWeekday) % 7;
    final days = DateUtils.getDaysInMonth(_month.year, _month.month);
    final cells = <DateTime?>[
      for (var i = 0; i < blanks; i++) null,
      for (var day = 1; day <= days; day++) DateTime(_month.year, _month.month, day),
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => _showMonth(-1),
                tooltip: l10n.previousMonth,
                icon: Icon(Icons.chevron_left, color: AppTheme.textPrimary),
              ),
              Expanded(
                child: Text(
                  language == 'vi'
                      ? 'Tháng ${_month.month} ${_month.year}'
                      : DateFormat.yMMMM(language).format(_month),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _showMonth(1),
                tooltip: l10n.nextMonth,
                icon: Icon(Icons.chevron_right, color: AppTheme.textPrimary),
              ),
            ],
          ),
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Text(
                    // 1/1/2024 là thứ Hai.
                    DateFormat.E(language).format(DateTime(2024, 1, firstWeekday + i)),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          for (var row = 0; row < cells.length; row += 7)
            Row(
              children: [
                for (final day in cells.sublist(row, row + 7))
                  Expanded(
                    child: day == null
                        ? const SizedBox.shrink()
                        : _buildDay(day, byDay[day] ?? const [], isToday: day == today),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildDay(DateTime day, List<Transaction> items, {required bool isToday}) {
    final net = netByCurrency(items, _currencyOf)[_currency];
    final isSelected = day == _selected;

    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => setState(() => _selected = day),
        child: Container(
          height: 52,
          margin: const EdgeInsets.all(1),
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryColor.withValues(alpha: 0.12) : null,
            borderRadius: BorderRadius.circular(8),
            border: isSelected ? Border.all(color: AppTheme.primaryColor) : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${day.day}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isToday ? FontWeight.bold : FontWeight.w500,
                  color: isToday ? AppTheme.primaryColor : AppTheme.textPrimary,
                ),
              ),
              if (net != null)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    compactAmount(net, Localizations.localeOf(context).languageCode),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: net == 0
                          ? AppTheme.textSecondary
                          : (net > 0 ? Colors.green : Colors.red),
                    ),
                  ),
                )
              else if (items.isNotEmpty)
                // Ngày chỉ có khoản ở loại tiền khác.
                Icon(Icons.circle, size: 6, color: AppTheme.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ô lịch chỉ rộng cỡ ngón tay nên luôn viết tắt, không theo cài đặt hiển thị số tiền.
String compactAmount(double amount, String language) {
  final format = NumberFormat.decimalPattern(language)..maximumFractionDigits = 1;
  final value = amount.abs();
  final (scaled, unit) = switch (value) {
    >= 1e9 => (value / 1e9, language == 'vi' ? 'tỷ' : 'B'),
    >= 1e6 => (value / 1e6, language == 'vi' ? 'tr' : 'M'),
    >= 1e3 => (value / 1e3, 'k'),
    _ => (value, ''),
  };
  final sign = amount == 0 ? '' : (amount > 0 ? '+' : '-');
  return AppMoneyFormat.leftToRight('$sign${format.format(scaled)}$unit');
}
