import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../transaction/domain/entities/transaction.dart';
import '../cubit/home_cubit.dart';
import '../../../../l10n/app_localizations.dart';

class RecentTransactions extends StatelessWidget {
  const RecentTransactions({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Định dạng ngày dài theo đúng ngôn ngữ đang chọn thay vì tự ghép chuỗi tiếng Việt —
    // đổi sang tiếng Anh thì tên thứ/tháng phải đổi theo, không chỉ mỗi label xung quanh.
    final dateFormat = DateFormat.yMMMMEEEEd(Localizations.localeOf(context).languageCode);

    // Giao dịch gần đây của MỌI ví, lấy chung từ HomeCubit — trước đây widget này
    // tự tạo TransactionCubit nên chỉ thấy giao dịch của một ví.
    return BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          final currencyFormat = NumberFormat.currency(symbol: '', decimalDigits: 0);
          final transactions =
              state is HomeLoaded ? state.overview.recentTransactions : <Transaction>[];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with title and link
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.recentTransactions,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {},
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
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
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
                            children: transactions
                                .take(5)
                                .map((tx) => _buildTransactionItem(tx, currencyFormat, dateFormat))
                                .toList(),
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
          const Icon(Icons.receipt_long_outlined, size: 48, color: AppTheme.textSecondary),
          const SizedBox(height: 8),
          Text(l10n.noTransactionsYet, style: const TextStyle(color: AppTheme.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(
    Transaction tx,
    NumberFormat currencyFormat,
    DateFormat dateFormat,
  ) {
    final isExpense = tx.type == TransactionType.expense;

    // Icon và màu lấy từ danh mục do API trả về, không đoán theo id nữa.
    final icon = _iconFor(tx.categoryIcon, tx.isTransfer);
    final color = _parseColor(tx.categoryColor, tx.isTransfer);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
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
                  style: const TextStyle(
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
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${_sign(tx)}${currencyFormat.format(tx.amount)}đ',
            style: TextStyle(
              color: _amountColor(tx, isExpense),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  /// Chuyển tiền hiển thị dấu theo chiều tiền chạy, nhưng màu trung tính vì
  /// nó không phải khoản thu hay chi.
  String _sign(Transaction tx) {
    if (tx.type == TransactionType.transferOut || tx.type == TransactionType.expense) {
      return '-';
    }
    return '+';
  }

  Color _amountColor(Transaction tx, bool isExpense) {
    if (tx.isTransfer) return AppTheme.textSecondary;
    return isExpense ? Colors.red : Colors.green;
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

  IconData _iconFor(String? icon, bool isTransfer) {
    if (isTransfer) return Icons.swap_horiz;

    switch (icon) {
      case 'restaurant':
        return Icons.restaurant_outlined;
      case 'home':
        return Icons.home_outlined;
      case 'directions_car':
        return Icons.directions_car_outlined;
      case 'shopping_bag':
        return Icons.shopping_bag_outlined;
      case 'coffee':
        return Icons.coffee_outlined;
      case 'school':
        return Icons.school_outlined;
      case 'receipt_long':
        return Icons.receipt_long_outlined;
      case 'work':
        return Icons.work_outlined;
      case 'handshake':
        return Icons.handshake_outlined;
      case 'star':
        return Icons.star_outline;
      default:
        return Icons.category_outlined;
    }
  }
}