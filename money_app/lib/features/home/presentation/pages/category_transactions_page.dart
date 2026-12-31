import 'package:flutter/material.dart';

import '../../../../core/finance/finance_service.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../transaction/domain/entities/transaction.dart';
import '../../../transaction/domain/repositories/transaction_repository.dart';
import '../../../transaction/presentation/pages/transaction_detail_page.dart';
import '../../../transaction/presentation/widgets/transaction_day_card.dart';
import '../../../../l10n/app_localizations.dart';

/// Danh sách giao dịch của một nhóm (một danh mục, hoặc một danh mục cha gộp cả các
/// con) trong một khoảng ngày — mở từ [GroupReportPage]: link "Danh sách giao dịch" ở
/// cuối trang, hoặc chạm vào một cột/khoảng ngày trên biểu đồ xu hướng.
///
/// [categoryIds] để trống (`null`) nghĩa là không lọc theo danh mục — hiện mọi giao
/// dịch thu/chi trong khoảng ngày, trừ hai vế chuyển ví (không phải thu cũng không phải
/// chi, xem [TransactionTypeExtension.isTransfer]). Dùng cho "Chi tiết thu nhập ròng",
/// nơi mỗi khoảng ngày gộp mọi danh mục lại chứ không tách riêng một nhóm.
class CategoryTransactionsPage extends StatefulWidget {
  final Set<String>? categoryIds;

  /// true = chỉ những khoản không tính vào báo cáo; false = bỏ chúng ra, để danh sách cộng
  /// lại khớp con số vừa bấm vào.
  final bool excludedOnly;
  final String title;
  final String? walletId;
  final DateTime? start;
  final DateTime? end;

  const CategoryTransactionsPage({
    super.key,
    this.categoryIds,
    this.excludedOnly = false,
    required this.title,
    this.walletId,
    this.start,
    this.end,
  });

  @override
  State<CategoryTransactionsPage> createState() =>
      _CategoryTransactionsPageState();
}

class _CategoryTransactionsPageState extends State<CategoryTransactionsPage> {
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
      pageSize: 500,
    );

    final categoryIds = widget.categoryIds;
    final filtered =
        transactions
            .where((t) => (currencies[t.walletId] ?? currency) == currency)
            .where((t) => t.excludeFromReport == widget.excludedOnly)
            .where(
              (t) => categoryIds == null
                  ? !t.type.isTransfer
                  : t.categoryId != null && categoryIds.contains(t.categoryId),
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

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.cardColor,
        elevation: 0,
        title: Text(
          widget.title,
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

          return _buildList(transactions);
        },
      ),
    );
  }

  Widget _buildList(List<Transaction> transactions) {
    final l10n = AppLocalizations.of(context)!;
    final days = groupByDay(transactions);

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: days.length,
      itemBuilder: (context, index) => TransactionDayCard(
        date: days[index].$1,
        transactions: days[index].$2,
        currencyOf: (_) => _currency,
        subtitleOf: (tx) => transactionSubtitle(l10n, tx, showWallet: widget.walletId == null),
        onTap: (tx) => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => TransactionDetailPage(transaction: tx, onChanged: _reload),
          ),
        ),
      ),
    );
  }
}
