import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/home_overview.dart';
import '../cubit/home_cubit.dart';

/// Điểm nhấn chi tiêu trong tháng: danh mục tốn nhiều nhất, trung bình mỗi ngày và
/// so sánh với tháng trước. Toàn bộ số liệu do API tính (`/transactions/overview`).
class MoneyInsider extends StatelessWidget {
  const MoneyInsider({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final overview = state is HomeLoaded ? state.overview : null;
        final currency = NumberFormat.currency(
          locale: 'vi_VN',
          symbol: (overview?.currency ?? 'VND') == 'VND' ? 'đ' : overview!.currency,
          decimalDigits: 0,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Money Insider',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: () => _showHelp(context),
                  child: const Icon(
                    Icons.help_outline,
                    color: AppTheme.textSecondary,
                    size: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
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
              child: _buildContent(state, overview, currency),
            ),
          ],
        );
      },
    );
  }

  Widget _buildContent(HomeState state, HomeOverview? overview, NumberFormat currency) {
    if (state is HomeLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    if (overview == null || overview.totalExpense <= 0) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Text(
            'Chưa đủ dữ liệu để phân tích tháng này',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ),
      );
    }

    final top = overview.topSpending.isNotEmpty ? overview.topSpending.first : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          top?.categoryName ?? 'Tổng chi tiêu',
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Tổng đã chi: ${currency.format(top?.amount ?? overview.totalExpense)}',
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Divider(),
        const SizedBox(height: 8),
        Text(
          'Tháng ${overview.month}/${overview.year}',
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Trung bình',
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${currency.format(overview.averageDailyExpense)}/ngày',
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                _buildCircularProgress(top?.percent ?? 0),
                const SizedBox(height: 4),
                _buildComparison(overview),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: () {},
            style: TextButton.styleFrom(foregroundColor: AppTheme.primaryColor),
            child: const Text('Xem chi tiết'),
          ),
        ),
      ],
    );
  }

  /// So với tháng trước. Tháng trước chưa có khoản chi nào thì không có gì để so.
  Widget _buildComparison(HomeOverview overview) {
    final change = overview.expenseChangePercent;

    if (change == null) {
      return const Text(
        'chưa có tháng trước để so',
        style: TextStyle(color: AppTheme.textSecondary, fontSize: 10),
      );
    }

    final increased = change > 0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          increased ? Icons.arrow_upward : Icons.arrow_downward,
          color: increased ? Colors.red : Colors.green,
          size: 12,
        ),
        const SizedBox(width: 2),
        Text(
          '${change.abs().toStringAsFixed(0)}% so với tháng trước',
          style: TextStyle(
            color: increased ? Colors.red : Colors.green,
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  /// Tỷ trọng của danh mục tốn nhiều nhất trên tổng chi của tháng.
  Widget _buildCircularProgress(double percent) {
    return SizedBox(
      width: 50,
      height: 50,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 50,
            height: 50,
            child: CircularProgressIndicator(
              value: (percent / 100).clamp(0.0, 1.0),
              strokeWidth: 5,
              backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
            ),
          ),
          Text(
            '${percent.toStringAsFixed(0)}%',
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _showHelp(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Money Insider'),
        content: const Text(
          'Danh mục bạn chi nhiều nhất trong tháng, mức chi trung bình mỗi ngày '
          'và so sánh với tháng trước.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }
}
