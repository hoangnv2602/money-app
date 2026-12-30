import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/finance/finance_service.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../core/utils/category_icons.dart';
import '../../../transaction/domain/entities/transaction.dart';
import '../../../transaction/domain/repositories/transaction_repository.dart';
import '../../../transaction/presentation/pages/transaction_detail_page.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/money_text.dart';

/// Danh sách giao dịch vay hoặc trả nợ/cho vay của một kỳ/ví — mở từ dòng "Nợ"/"Cho
/// vay" ở [ReportPage]. Không có màn tương ứng cho dòng "Khác": app chưa có loại giao
/// dịch nào ứng với nhãn đó, dòng ấy chỉ giữ chỗ cho tương lai.
class DebtTransactionsPage extends StatefulWidget {
  final TransactionType type;
  final String? walletId;
  final DateTime? start;
  final DateTime? end;

  const DebtTransactionsPage({
    super.key,
    required this.type,
    this.walletId,
    this.start,
    this.end,
  });

  @override
  State<DebtTransactionsPage> createState() => _DebtTransactionsPageState();
}

class _DebtTransactionsPageState extends State<DebtTransactionsPage> {
  late Future<List<Transaction>> _future;
  String _currency = FinanceService.defaultCurrency;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Transaction>> _load() async {
    final service = sl<FinanceService>();
    // Cùng cách suy loại tiền với màn báo cáo mở ra trang này, nên danh sách cộng lại
    // khớp đúng con số vừa bấm vào.
    final currency = await service.resolveCurrency(widget.walletId);
    final currencies = await service.walletCurrencies();
    _currency = currency;

    final transactions = await sl<TransactionRepository>().getTransactions(
      walletId: widget.walletId,
      startDate: widget.start,
      endDate: widget.end,
      pageSize: 200,
    );

    final filtered = transactions
        .where(
          (t) =>
              t.type == widget.type &&
              (currencies[t.walletId] ?? currency) == currency,
        )
        .toList()
      ..sort((a, b) => b.transactionDate.compareTo(a.transactionDate));

    return filtered;
  }

  Future<void> _reload() async {
    final future = _load();
    setState(() => _future = future);
    await future;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = widget.type == TransactionType.debt
        ? l10n.debtLabel
        : l10n.lendLabel;
    final dateFormat = DateFormat.yMMMMEEEEd(
      Localizations.localeOf(context).languageCode,
    );

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.cardColor,
        elevation: 0,
        title: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<List<Transaction>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final transactions = snapshot.data ?? [];
          if (transactions.isEmpty) {
            return Center(
              child: Text(
                l10n.noDataForPeriod,
                style: TextStyle(color: AppTheme.textSecondary),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: transactions.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) =>
                _buildRow(context, transactions[index], dateFormat),
          );
        },
      ),
    );
  }

  Widget _buildRow(
    BuildContext context,
    Transaction tx,
    DateFormat dateFormat,
  ) {
    final color = parseCategoryColor(tx.categoryColor);

    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                TransactionDetailPage(transaction: tx, onChanged: _reload),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                categoryIcon(tx.categoryIcon),
                color: color,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tx.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      if (tx.subtitle != null) tx.subtitle!,
                      dateFormat.format(tx.transactionDate),
                      if (tx.walletName != null) tx.walletName!,
                    ].join(' • '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            MoneyText(
              // Vay làm số dư tăng, trả nợ/cho vay làm số dư giảm — cùng dấu với
              // TxnType.balanceSign phía FinanceCalculator.
              maxShare: 0.45,
              AppMoneyFormat.signed(
                tx.amount,
                _currency,
                positive: tx.type == TransactionType.debt,
              ),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: tx.type == TransactionType.debt
                    ? AppTheme.successColor
                    : AppTheme.errorColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
