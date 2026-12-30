import 'package:flutter/material.dart';

import '../../../../core/utils/app_date_format.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/budget.dart';
import '../../domain/entities/budget_overview.dart';
import '../../domain/entities/budget_period_type.dart';

/// Một dòng ngân sách: đã chi/hạn mức, thanh tiến độ có vạch hôm nay, khoảng ngày.
class BudgetProgressRow extends StatelessWidget {
  final Budget budget;
  final String name;
  final IconData icon;
  final Color color;

  const BudgetProgressRow({
    super.key,
    required this.budget,
    required this.name,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final pace = BudgetOverview.pace(budget, now);
    final isOver = pace == BudgetPace.over;
    final barColor = switch (pace) {
      BudgetPace.over => Colors.red,
      BudgetPace.fast => AppTheme.warningColor,
      BudgetPace.onTrack => AppTheme.successColor,
    };
    final tileColor = isOver ? Colors.red : color;
    final small = TextStyle(fontSize: 11, color: AppTheme.textSecondary);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: tileColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              isOver ? Icons.warning_amber_rounded : icon,
              color: tileColor,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isOver
                          ? l10n.budgetOverBy(AppMoneyFormat.currency(
                              budget.spentAmount - budget.amount, budget.currency))
                          : '${AppMoneyFormat.decimal(budget.spentAmount)} / '
                              '${AppMoneyFormat.decimal(budget.amount)}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isOver ? Colors.red : AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                BudgetBar(
                  progress: budget.usagePercent / 100,
                  color: barColor,
                  marker: budget.coversDate(now)
                      ? BudgetOverview.elapsedShare(budget, now)
                      : null,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _details(l10n),
                        overflow: TextOverflow.ellipsis,
                        style: small,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isOver
                          ? l10n.budgetLimitOf(
                              AppMoneyFormat.currency(budget.amount, budget.currency))
                          : l10n.budgetLeft(AppMoneyFormat.currency(
                              budget.remainingAmount, budget.currency)),
                      style: small,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _details(AppLocalizations l10n) {
    final range = '${AppDateFormat.dayMonth(budget.startDate)} - '
        '${AppDateFormat.dayMonth(budget.endDate)}';
    final type = switch (budget.periodType) {
      BudgetPeriodType.month => null,
      BudgetPeriodType.week => l10n.periodTypeWeek,
      BudgetPeriodType.quarter => l10n.periodTypeQuarter,
      BudgetPeriodType.year => l10n.periodTypeYear,
      BudgetPeriodType.custom => l10n.periodTypeCustom,
    };

    return [
      ?type,
      range,
      // Áp cho mọi ví là mặc định, chỉ nói ra khi ngân sách bị bó vào một ví.
      ?budget.walletName,
      if (budget.isProjected) l10n.budgetProjected,
    ].join(', ');
  }
}

/// Thanh tiến độ, [marker] là vị trí của hôm nay trong kỳ (0..1).
class BudgetBar extends StatelessWidget {
  final double progress;
  final Color color;
  final double? marker;

  const BudgetBar({super.key, required this.progress, required this.color, this.marker});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 14,
      child: LayoutBuilder(
        builder: (context, constraints) => Stack(
          alignment: Alignment.centerLeft,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                minHeight: 8,
                backgroundColor: AppTheme.borderColor,
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
            if (marker case final m?)
              Positioned(
                left: (constraints.maxWidth * m - 1).clamp(0.0, constraints.maxWidth - 2),
                top: 0,
                bottom: 0,
                child: Container(width: 2, color: AppTheme.textPrimary),
              ),
          ],
        ),
      ),
    );
  }
}
