import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/finance/finance_service.dart';
import '../../../../core/utils/app_money_format.dart';
import '../cubit/home_cubit.dart';
import '../pages/report_page.dart';
import '../../../../l10n/app_localizations.dart';
import 'top_spending.dart';
import '../../../../core/widgets/money_text.dart';

/// Tổng thu/chi của tháng, nằm trong thẻ số dư đầu trang nên chữ màu trắng, lấy từ `/transactions/overview` (gộp mọi ví).
/// Hai vế chuyển tiền đã bị server loại khỏi các con số này.
class MonthlyReport extends StatelessWidget {
  /// False khi người dùng đang che số dư.
  final bool showAmounts;

  const MonthlyReport({super.key, this.showAmounts = true});

  static final _secondary = Colors.white.withValues(alpha: 0.8);

  void _openReport(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ReportPage(initialPeriodIndex: homePeriodIndex(context))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final overview = state is HomeLoaded ? state.overview : null;
        final currencyCode = overview?.currency ?? FinanceService.defaultCurrency;

        final income = overview?.totalIncome ?? 0;
        final expense = overview?.totalExpense ?? 0;
        String money(double value) => overview == null
            ? '…'
            : showAmounts
            ? AppMoneyFormat.currency(value, currencyCode)
            : '●●●●●●';

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _openReport(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      overview == null
                          ? l10n.reportThisMonth
                          : l10n.reportForMonth(overview.month, overview.year),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Cả khối đều bấm được, viên này chỉ để người dùng biết điều đó.
                  Container(
                    padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 6, 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
                    ),
                    child: Row(
                      children: [
                        Text(
                          l10n.viewReport,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: Colors.white, size: 18),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Mỗi số một dòng: xếp hai cột thì số tiền hàng trăm triệu không đủ chỗ.
              _row(Icons.south_west, l10n.totalIncome, money(income)),
              const SizedBox(height: 8),
              _row(Icons.north_east, l10n.totalSpentLabel, money(expense)),
              if (income > 0) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (expense / income).clamp(0.0, 1.0),
                    minHeight: 6,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    valueColor: const AlwaysStoppedAnimation(Colors.white),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  expense > income
                      ? '${l10n.overspent} ${money(expense - income)}'
                      : l10n.percentOfIncomeSpent((expense / income * 100).toStringAsFixed(0)),
                  style: TextStyle(color: _secondary, fontSize: 12),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _row(IconData icon, String label, String amount) => Row(
    children: [
      Icon(icon, size: 16, color: _secondary),
      const SizedBox(width: 6),
      Text(label, style: TextStyle(color: _secondary, fontSize: 14)),
      const SizedBox(width: 12),
      Expanded(
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: MoneyText(
            amount,
            style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    ],
  );
}
