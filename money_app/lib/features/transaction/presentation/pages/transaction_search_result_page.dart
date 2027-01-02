import 'dart:async';

import 'package:flutter/material.dart';

import '../widgets/transaction_actions.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/finance/finance_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../core/widgets/status_view.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/transaction_search_filter.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../widgets/transaction_day_card.dart';
import 'transaction_detail_page.dart';
import '../../../../core/utils/category_icon_set.dart';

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
        title: Text(l10n.searchResults),
      ),
      body: _buildBody(l10n),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_error case final error?) {
      return LoadError(
        title: error,
        onRetry: () {
          setState(() => _error = null);
          _load();
        },
      );
    }

    final found = _found;
    if (found == null) return const Center(child: CircularProgressIndicator());

    if (found.isEmpty) {
      return EmptyState(icon: AppIcon.search, message: l10n.searchNothingFound);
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
          onLongPress: (tx) => showTransactionMenu(
            context,
            tx,
            currency: _currencyOf(tx),
            onChanged: _load,
          ),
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
                color: AppTheme.successColor,
                icon: Icons.south_west,
              ),
            ],
            if (expense > 0) ...[
              const SizedBox(height: 6),
              MoneyRow(
                label: l10n.moneyOut,
                amount: AppMoneyFormat.signed(expense, currency, positive: false),
                color: AppTheme.errorColor,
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
