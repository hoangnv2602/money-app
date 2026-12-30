import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../domain/entities/home_overview.dart';
import '../cubit/home_cubit.dart';
import '../pages/report_page.dart';
import '../../../../l10n/app_localizations.dart';

/// Tổng thu/chi của tháng, lấy từ `/transactions/overview` (gộp mọi ví).
/// Hai vế chuyển tiền đã bị server loại khỏi các con số này.
class MonthlyReport extends StatelessWidget {
  const MonthlyReport({super.key});

  void _openReport(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ReportPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final overview = state is HomeLoaded ? state.overview : null;
        final currencyCode = overview?.currency ?? 'VND';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  overview == null
                      ? l10n.reportThisMonth
                      : l10n.reportForMonth(overview.month, overview.year),
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                GestureDetector(
                  onTap: () => _openReport(context),
                  child: Text(
                    l10n.viewReport,
                    style: TextStyle(
                      color: AppTheme.primaryColor,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () => _openReport(context),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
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
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _buildSummaryItem(
                                  label: l10n.totalSpentLabel,
                                  value: AppMoneyFormat.currency(
                                    overview?.totalExpense ?? 0,
                                    currencyCode,
                                  ),
                                  color: Colors.red,
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 40,
                                color: AppTheme.borderColor,
                              ),
                              Expanded(
                                child: _buildSummaryItem(
                                  label: l10n.totalIncome,
                                  value: AppMoneyFormat.currency(
                                    overview?.totalIncome ?? 0,
                                    currencyCode,
                                  ),
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildNetRow(l10n, overview, currencyCode),
                        ],
                      ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Chênh lệch thu - chi, kèm thanh thể hiện tỷ lệ chi trên thu.
  Widget _buildNetRow(
    AppLocalizations l10n,
    HomeOverview? overview,
    String currencyCode,
  ) {
    final income = overview?.totalIncome ?? 0;
    final expense = overview?.totalExpense ?? 0;
    final net = overview?.netAmount ?? 0;

    // Chưa có khoản thu nào thì không tính được tỷ lệ; để thanh đầy nếu đã tiêu.
    final ratio = income <= 0
        ? (expense > 0 ? 1.0 : 0.0)
        : (expense / income).clamp(0.0, 1.0);
    final isOverspent = net < 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isOverspent ? l10n.overspent : l10n.remainingThisMonth,
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
              ),
            ),
            Text(
              AppMoneyFormat.currency(net.abs(), currencyCode),
              style: TextStyle(
                color: isOverspent ? Colors.red : AppTheme.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            backgroundColor: AppTheme.borderColor,
            valueColor: AlwaysStoppedAnimation(
              isOverspent ? Colors.red : AppTheme.primaryColor,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          income <= 0
              ? l10n.noIncomeRecordedThisMonth
              : l10n.percentOfIncomeSpent((ratio * 100).toStringAsFixed(0)),
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildSummaryItem({
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
