import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/home_overview.dart';
import '../cubit/home_cubit.dart';
import '../../../../l10n/app_localizations.dart';

/// Điểm nhấn chi tiêu trong tháng: danh mục tốn nhiều nhất, trung bình mỗi ngày và
/// so sánh với tháng trước. Toàn bộ số liệu do API tính (`/transactions/overview`).
class MoneyInsider extends StatelessWidget {
  const MoneyInsider({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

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
              child: _buildContent(l10n, state, overview, currency),
            ),
          ],
        );
      },
    );
  }

  Widget _buildContent(
    AppLocalizations l10n,
    HomeState state,
    HomeOverview? overview,
    NumberFormat currency,
  ) {
    if (state is HomeLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    if (overview == null || overview.totalExpense <= 0) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Text(
            l10n.notEnoughDataThisMonth,
            style: const TextStyle(color: AppTheme.textSecondary),
          ),
        ),
      );
    }

    final top = overview.topSpending.isNotEmpty ? overview.topSpending.first : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          top?.categoryName ?? l10n.totalExpense,
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.totalSpentValue(currency.format(top?.amount ?? overview.totalExpense)),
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
          l10n.monthYear(overview.month, overview.year),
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
                  Text(
                    l10n.average,
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.perDayValue(currency.format(overview.averageDailyExpense)),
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
                _buildComparison(l10n, overview),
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
            child: Text(l10n.viewDetails),
          ),
        ),
      ],
    );
  }

  /// So với tháng trước. Tháng trước chưa có khoản chi nào thì không có gì để so.
  Widget _buildComparison(AppLocalizations l10n, HomeOverview overview) {
    final change = overview.expenseChangePercent;

    if (change == null) {
      return Text(
        l10n.noPreviousMonthToCompare,
        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10),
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
          l10n.percentVsLastMonth(change.abs().toStringAsFixed(0)),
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
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Money Insider'),
        content: Text(l10n.moneyInsiderHelpText),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }
}
