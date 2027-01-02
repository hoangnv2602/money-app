import 'package:flutter/material.dart';

import '../../../../core/widgets/category_glyph.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/budget.dart';
import '../../domain/entities/budget_overview.dart';
import '../../domain/entities/budget_period_type.dart';
import '../../../../core/widgets/money_text.dart';

/// Một dòng ngân sách: đã chi/hạn mức, thanh tiến độ có vạch hôm nay, khoảng ngày.
class BudgetProgressRow extends StatelessWidget {
  final Budget budget;
  final String name;
  /// Icon của danh mục, null = ngân sách tổng.
  final String? icon;
  final Color color;

  const BudgetProgressRow({
    super.key,
    required this.budget,
    required this.name,
    this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final pace = BudgetOverview.pace(budget, now);
    final isOver = pace == BudgetPace.over;
    final barColor = switch (pace) {
      BudgetPace.over => AppTheme.errorColor,
      BudgetPace.fast => AppTheme.warningColor,
      BudgetPace.onTrack => AppTheme.successColor,
    };
    final tileColor = isOver ? AppTheme.errorColor : color;
    final small = TextStyle(fontSize: 11, color: AppTheme.textSecondary);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          isOver || icon == null
              ? LeadingIconChip(
                  icon: isOver ? Icons.warning_amber_rounded : Icons.pie_chart,
                  color: tileColor,
                  isRound: true,
                )
              : CategoryIconTile(icon, color: tileColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NameAndMoney(
                  name: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  money: MoneyText(
                    isOver
                        ? l10n.budgetOverBy(AppMoneyFormat.currency(
                            budget.spentAmount - budget.amount, budget.currency))
                        : '${AppMoneyFormat.decimal(budget.spentAmount)} / '
                            '${AppMoneyFormat.decimal(budget.amount)}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isOver ? AppTheme.errorColor : AppTheme.textSecondary,
                    ),
                  ),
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
                NameAndMoney(
                  name: Text(
                    _details(l10n),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: small,
                  ),
                  money: MoneyText(
                    isOver
                        ? l10n.budgetLimitOf(
                            AppMoneyFormat.currency(budget.amount, budget.currency))
                        : l10n.budgetLeft(AppMoneyFormat.currency(
                            budget.remainingAmount, budget.currency)),
                    style: small,
                  ),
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
          alignment: AlignmentDirectional.centerStart,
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
              PositionedDirectional(
                start: (constraints.maxWidth * m - 1).clamp(0.0, constraints.maxWidth - 2),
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
