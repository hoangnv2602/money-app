import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/finance/finance_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../domain/entities/home_overview.dart';
import '../cubit/home_cubit.dart';
import '../pages/report_page.dart';
import '../../../../l10n/app_localizations.dart';
import 'top_spending.dart';
import '../../../../core/widgets/money_text.dart';

/// Tổng thu/chi của tháng, lấy từ `/transactions/overview` (gộp mọi ví).
/// Hai vế chuyển tiền đã bị server loại khỏi các con số này.
class MonthlyReport extends StatelessWidget {
  const MonthlyReport({super.key});

  void _openReport(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReportPage(initialPeriodIndex: homePeriodIndex(context)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final overview = state is HomeLoaded ? state.overview : null;
        final currencyCode = overview?.currency ?? FinanceService.defaultCurrency;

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
                          MoneyRow(
                            label: l10n.totalSpentLabel,
                            amount: AppMoneyFormat.currency(
                              overview?.totalExpense ?? 0,
                              currencyCode,
                            ),
                            color: Colors.red,
                          ),
                          const SizedBox(height: 8),
                          MoneyRow(
                            label: l10n.totalIncome,
                            amount: AppMoneyFormat.currency(
                              overview?.totalIncome ?? 0,
                              currencyCode,
                            ),
                            color: Colors.green,
                          ),
                          Divider(height: 21, color: AppTheme.borderColor),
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
        MoneyRow(
          label: isOverspent ? l10n.overspent : l10n.remainingThisMonth,
          amount: AppMoneyFormat.currency(net.abs(), currencyCode),
          color: isOverspent ? Colors.red : AppTheme.textPrimary,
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
}
