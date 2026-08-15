import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../transaction/presentation/cubit/transaction_cubit.dart';
import '../../../transaction/domain/entities/transaction.dart';

class RecentTransactions extends StatelessWidget {
  const RecentTransactions({super.key});

  String _formatVietnameseDate(DateTime date) {
    // Map weekday to Vietnamese
    const weekdays = ['Thứ Hai', 'Thứ Ba', 'Thứ Tư', 'Thứ Năm', 'Thứ Sáu', 'Thứ Bảy', 'Chủ Nhật'];
    final weekday = weekdays[date.weekday - 1];
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$weekday, $day tháng $month ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<TransactionCubit>()..loadTransactions(),
      child: BlocBuilder<TransactionCubit, TransactionState>(
        builder: (context, txState) {
          final currencyFormat = NumberFormat.currency(symbol: '', decimalDigits: 0);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with title and link
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Giao dịch gần đây',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {},
                    child: const Text(
                      'Xem tất cả',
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
                child: txState is TransactionLoading
                    ? const Center(child: CircularProgressIndicator())
                    : txState is TransactionLoaded && txState.transactions.isNotEmpty
                        ? Column(
                            children: txState.transactions
                                .take(3)
                                .map((tx) => _buildTransactionItem(tx, currencyFormat))
                                .toList(),
                          )
                        : _buildEmptyState(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        children: [
          Icon(Icons.receipt_long_outlined, size: 48, color: AppTheme.textSecondary),
          SizedBox(height: 8),
          Text('Chưa có giao dịch', style: TextStyle(color: AppTheme.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(Transaction tx, NumberFormat currencyFormat) {
    final isExpense = tx.type == TransactionType.expense;

    // Mock category icon (in real app, get from category)
    IconData icon;
    Color color;
    switch (tx.categoryId.toString()) {
      case '1':
        icon = Icons.school_outlined;
        color = Colors.blue;
        break;
      case '2':
        icon = Icons.shopping_bag_outlined;
        color = Colors.orange;
        break;
      case '3':
        icon = Icons.receipt_long_outlined;
        color = Colors.purple;
        break;
      default:
        icon = Icons.category_outlined;
        color = Colors.grey;
    }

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
                  tx.description,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _formatVietnameseDate(tx.createdAt),
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${isExpense ? '-' : '+'}${currencyFormat.format(tx.amount)}đ',
            style: TextStyle(
              color: isExpense ? Colors.red : Colors.green,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}