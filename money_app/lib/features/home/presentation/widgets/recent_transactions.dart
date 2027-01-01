import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/finance/finance_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../core/utils/category_icons.dart';
import '../../../transaction/domain/entities/transaction.dart';
import '../../../transaction/presentation/pages/transaction_detail_page.dart';
import '../../../wallet/presentation/cubit/wallet_cubit.dart';
import '../cubit/home_cubit.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/money_text.dart';

class RecentTransactions extends StatelessWidget {
  final VoidCallback onViewAll;

  const RecentTransactions({super.key, required this.onViewAll});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Định dạng ngày dài theo đúng ngôn ngữ đang chọn thay vì tự ghép chuỗi tiếng Việt —
    // đổi sang tiếng Anh thì tên thứ/tháng phải đổi theo, không chỉ mỗi label xung quanh.
    final dateFormat = DateFormat.MMMd(Localizations.localeOf(context).languageCode);

    // Giao dịch gần đây của MỌI ví, lấy chung từ HomeCubit — trước đây widget này
    // tự tạo TransactionCubit nên chỉ thấy giao dịch của một ví.
    return BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          final transactions =
              state is HomeLoaded ? state.overview.recentTransactions : <Transaction>[];

          // Bản ghi giao dịch không mang loại tiền, phải tra theo ví của nó.
          final walletState = context.watch<WalletCubit>().state;
          final currencies = {
            if (walletState is WalletLoaded)
              for (final w in walletState.ownWallets) w.id: w.currency,
          };
          String currencyOf(Transaction tx) =>
              currencies[tx.walletId] ??
              (state is HomeLoaded ? state.overview.currency : FinanceService.defaultCurrency);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with title and link
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.recentTransactions,
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  GestureDetector(
                    onTap: onViewAll,
                    child: Text(
                      l10n.viewAll,
                      style: TextStyle(
                        color: AppTheme.primaryColor,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Block content
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.cardColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: state is HomeLoading
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : transactions.isNotEmpty
                        ? Column(
                            children: [
                              for (final (index, tx) in transactions.take(5).indexed) ...[
                                if (index > 0)
                                  Divider(height: 1, color: AppTheme.subtleColor),
                                _buildTransactionItem(context, tx, dateFormat, currencyOf(tx)),
                              ],
                            ],
                          )
                        : _buildEmptyState(l10n),
              ),
            ],
          );
        },
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Column(
        children: [
          Icon(Icons.receipt_long_outlined, size: 48, color: AppTheme.textSecondary),
          const SizedBox(height: 8),
          Text(l10n.noTransactionsYet, style: TextStyle(color: AppTheme.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(
    BuildContext context,
    Transaction tx,
    DateFormat dateFormat,
    String currency,
  ) {

    // Icon và màu lấy từ danh mục do API trả về, không đoán theo id nữa.
    final icon = tx.isTransfer
        ? Icons.swap_horiz
        : tx.isAdjustment
            ? Icons.tune
            : categoryIcon(tx.categoryIcon);
    final color = _parseColor(tx.categoryColor, tx.isTransfer);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _openDetail(context, tx),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tx.title,
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    // Ngày của giao dịch, không phải ngày bản ghi được tạo.
                    [
                      if (tx.subtitle != null) tx.subtitle!,
                      dateFormat.format(tx.transactionDate),
                      if (tx.walletName != null) tx.walletName!,
                    ].join(' • '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
              AppMoneyFormat.signed(tx.amount, currency, positive: !tx.type.isOutgoing),
              style: TextStyle(
                color: _amountColor(tx),
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openDetail(BuildContext context, Transaction tx) {
    final home = context.read<HomeCubit>();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TransactionDetailPage(transaction: tx, onChanged: home.refresh),
      ),
    );
  }

  /// Chuyển tiền và điều chỉnh số dư mang màu trung tính vì không phải thu hay chi.
  Color _amountColor(Transaction tx) {
    if (tx.isTransfer || tx.isAdjustment) return AppTheme.textSecondary;
    return tx.type.isOutgoing ? Colors.red : Colors.green;
  }

  Color _parseColor(String? hex, bool isTransfer) {
    if (isTransfer) return Colors.blueGrey;
    if (hex == null || hex.isEmpty) return Colors.grey;
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return Colors.grey;
    }
  }
}
