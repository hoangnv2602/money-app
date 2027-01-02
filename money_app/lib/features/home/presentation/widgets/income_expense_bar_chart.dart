import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Cột thu và cột chi đứng cạnh nhau cho vài kỳ liên tiếp; kỳ cuối là kỳ đang xem.
class IncomeExpenseBarChart extends StatelessWidget {
  final List<({String label, double income, double expense})> periods;
  final double height;

  const IncomeExpenseBarChart({super.key, required this.periods, this.height = 96});

  @override
  Widget build(BuildContext context) {
    final max = periods.fold<double>(
      0,
      (m, p) => [m, p.income, p.expense].reduce((a, b) => a > b ? a : b),
    );

    return Row(
      children: [
        for (final (index, period) in periods.indexed)
          Expanded(
            child: Column(
              children: [
                SizedBox(
                  height: height,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _bar(period.income, max, AppTheme.chartIncome),
                      const SizedBox(width: 3),
                      _bar(period.expense, max, AppTheme.chartExpense),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  period.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight:
                        index == periods.length - 1 ? FontWeight.w700 : FontWeight.normal,
                    color: index == periods.length - 1
                        ? AppTheme.primaryColor
                        : AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _bar(double value, double max, Color color) => Container(
        width: 14,
        // Có phát sinh thì luôn thấy một vạch: cột 0,3 điểm ảnh trông y như không có gì.
        height: value <= 0 || max <= 0 ? 0 : (value / max * height).clamp(2.0, height),
        decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
        ),
      );
}
