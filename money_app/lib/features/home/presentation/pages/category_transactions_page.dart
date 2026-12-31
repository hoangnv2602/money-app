import 'package:flutter/material.dart';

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

/// Danh sách giao dịch của một nhóm (một danh mục, hoặc một danh mục cha gộp cả các
/// con) trong một khoảng ngày — mở từ [GroupReportPage]: link "Danh sách giao dịch" ở
/// cuối trang, hoặc chạm vào một cột/khoảng ngày trên biểu đồ xu hướng.
///
/// [categoryIds] để trống (`null`) nghĩa là không lọc theo danh mục — hiện mọi giao
/// dịch thu/chi trong khoảng ngày, trừ hai vế chuyển ví (không phải thu cũng không phải
/// chi, xem [TransactionTypeExtension.isTransfer]). Dùng cho "Chi tiết thu nhập ròng",
/// nơi mỗi khoảng ngày gộp mọi danh mục lại chứ không tách riêng một nhóm.
///
/// Giao diện dòng/nhóm theo ngày cố tình giống hệt sổ giao dịch
/// (`transaction_list_page.dart`) — cùng một danh sách giao dịch mà mỗi nơi vẽ một
/// kiểu thì người dùng phải học lại cách đọc, dù dữ liệu chẳng khác gì nhau.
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
    final grouped = <DateTime, List<Transaction>>{};
    for (final tx in transactions) {
      final date = DateTime(
        tx.transactionDate.year,
        tx.transactionDate.month,
        tx.transactionDate.day,
      );
      grouped.putIfAbsent(date, () => []).add(tx);
    }

    final sortedDates = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sortedDates.length,
      itemBuilder: (context, index) =>
          _buildDayCard(sortedDates[index], grouped[sortedDates[index]]!),
    );
  }

  Widget _buildDayCard(DateTime date, List<Transaction> dayTransactions) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  date.day.toString(),
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _weekdayOf(date),
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        _monthYearOf(date),
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                MoneyText(
                  maxShare: 0.45,
                  AppMoneyFormat.signed(
                    _dayTotal(dayTransactions),
                    _currency,
                    positive: _dayTotal(dayTransactions) >= 0,
                  ),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _dayTotal(dayTransactions) >= 0
                        ? AppTheme.successColor
                        : AppTheme.errorColor,
                  ),
                ),
              ],
            ),
          ),
          for (var i = 0; i < dayTransactions.length; i++)
            _buildRow(
              dayTransactions[i],
              isLast: i == dayTransactions.length - 1,
            ),
        ],
      ),
    );
  }

  Widget _buildRow(Transaction tx, {required bool isLast}) {
    final color = parseCategoryColor(tx.categoryColor);
    final isOutgoing =
        tx.type == TransactionType.expense ||
        tx.type == TransactionType.transferOut ||
        tx.type == TransactionType.debtOut;

    return InkWell(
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          border: isLast
              ? null
              : Border(bottom: BorderSide(color: AppTheme.subtleColor)),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                tx.isTransfer
                    ? Icons.swap_horiz
                    : categoryIcon(tx.categoryIcon),
                color: color,
                size: 18,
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
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  if (_subtitleOf(tx) case final sub?) ...[
                    const SizedBox(height: 2),
                    Text(
                      sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            MoneyText(
              maxShare: 0.45,
              AppMoneyFormat.signed(tx.amount, _currency, positive: !isOutgoing),
              style: TextStyle(
                color: tx.isTransfer
                    ? AppTheme.textSecondary
                    : (isOutgoing
                          ? AppTheme.errorColor
                          : AppTheme.successColor),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Dòng nhỏ dưới tên: ghi chú, kèm tên ví khi đang xem gộp nhiều ví — giống hệt
  /// `_subtitleOf` của sổ giao dịch.
  String? _subtitleOf(Transaction tx) {
    final parts = [
      ?tx.subtitle,
      if (widget.walletId == null && tx.walletName != null) tx.walletName!,
    ];

    return parts.isEmpty ? null : parts.join(' • ');
  }

  double _dayTotal(List<Transaction> transactions) {
    return transactions.fold<double>(0, (sum, tx) {
      switch (tx.type) {
        case TransactionType.expense:
        case TransactionType.transferOut:
        case TransactionType.debtOut:
        case TransactionType.adjustmentDecrease:
          return sum - tx.amount;
        case TransactionType.income:
        case TransactionType.debt:
        case TransactionType.transferIn:
        case TransactionType.adjustmentIncrease:
          return sum + tx.amount;
      }
    });
  }

  String _weekdayOf(DateTime date) {
    if (Localizations.localeOf(context).languageCode != 'vi') {
      return _weekdayEn[date.weekday % 7];
    }
    const weekdays = ['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7'];
    return 'Thứ ${weekdays[date.weekday % 7]}';
  }

  static const _weekdayEn = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  String _monthYearOf(DateTime date) {
    if (Localizations.localeOf(context).languageCode != 'vi') {
      return '${_monthEn[date.month - 1]} ${date.year}';
    }
    return 'Tháng ${date.month} ${date.year}';
  }

  static const _monthEn = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
}
