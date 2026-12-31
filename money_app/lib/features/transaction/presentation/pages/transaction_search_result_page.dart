import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/finance/finance_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/transaction_search_filter.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../widgets/transaction_day_card.dart';
import 'transaction_detail_page.dart';

class TransactionSearchResultPage extends StatefulWidget {
  final TransactionSearchFilter filter;

  const TransactionSearchResultPage({super.key, required this.filter});

  @override
  State<TransactionSearchResultPage> createState() => _TransactionSearchResultPageState();
}

class _TransactionSearchResultPageState extends State<TransactionSearchResultPage> {
  List<Transaction>? _found;
  Map<String, String> _currencies = const {};
  String? _error;
  StreamSubscription<void>? _changes;

  @override
  void initState() {
    super.initState();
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
      final currencies = await sl<FinanceService>().walletCurrencies();
      final all = await sl<TransactionRepository>()
          .getTransactions(walletId: widget.filter.wallet?.id);
      if (!mounted) return;
      setState(() {
        _currencies = currencies;
        _found = all.where(widget.filter.matches).toList();
        _error = null;
      });
    } catch (e) {
      if (mounted && _found == null) setState(() => _error = AppException.from(e).message);
    }
  }

  String _currencyOf(Transaction tx) =>
      _currencies[tx.walletId] ?? FinanceService.defaultCurrency;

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
          l10n.searchResults,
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

    final found = _found;
    if (found == null) return const Center(child: CircularProgressIndicator());

    if (found.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.searchNothingFound,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ),
      );
    }

    final days = groupByDay(found);
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: days.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) return _buildTotals(l10n, found);

        final (date, transactions) = days[index - 1];
        return TransactionDayCard(
          date: date,
          transactions: transactions,
          currencyOf: _currencyOf,
          subtitleOf: (tx) =>
              transactionSubtitle(l10n, tx, showWallet: widget.filter.wallet == null),
          onTap: (tx) => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => TransactionDetailPage(transaction: tx, onChanged: _load),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTotals(AppLocalizations l10n, List<Transaction> found) {
    // Cùng cách cộng với phần tổng ở sổ giao dịch.
    final counted =
        found.where((tx) => !tx.isTransfer && !tx.isAdjustment && !tx.excludeFromReport);
    final totals = <String, (double, double)>{};
    for (final tx in counted) {
      final (income, expense) = totals[_currencyOf(tx)] ?? (0.0, 0.0);
      totals[_currencyOf(tx)] =
          tx.type.isOutgoing ? (income, expense + tx.amount) : (income + tx.amount, expense);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.transactionCount(found.length),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          for (final MapEntry(key: currency, value: (income, expense)) in totals.entries) ...[
            if (income > 0) ...[
              const SizedBox(height: 6),
              MoneyRow(
                label: l10n.moneyIn,
                amount: AppMoneyFormat.signed(income, currency, positive: true),
                color: Colors.green,
                icon: Icons.south_west,
              ),
            ],
            if (expense > 0) ...[
              const SizedBox(height: 6),
              MoneyRow(
                label: l10n.moneyOut,
                amount: AppMoneyFormat.signed(expense, currency, positive: false),
                color: Colors.red,
                icon: Icons.north_east,
              ),
            ],
          ],
          if (counted.length < found.length) ...[
            const SizedBox(height: 8),
            Text(
              l10n.searchTotalsNote,
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}
