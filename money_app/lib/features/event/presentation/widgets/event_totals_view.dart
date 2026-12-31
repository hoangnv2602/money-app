import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/event_cubit.dart';

/// Đã chi/đã thu của một sự kiện, mỗi loại tiền một cụm.
class EventTotalsView extends StatelessWidget {
  final EventTotals totals;
  final double fontSize;

  const EventTotalsView({super.key, required this.totals, this.fontSize = 14});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (totals.isEmpty) {
      return Text(
        l10n.eventNothingYet,
        style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final MapEntry(key: currency, value: total) in totals.entries) ...[
          _row(l10n.eventSpent, total.expense, currency, AppTheme.errorColor),
          if (total.income > 0) _row(l10n.eventReceived, total.income, currency, AppTheme.successColor),
        ],
      ],
    );
  }

  Widget _row(String label, double amount, String currency, Color color) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
            const SizedBox(width: 12),
            MoneyText(
              maxShare: 0.6,
              AppMoneyFormat.currency(amount, currency),
              style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w600, color: color),
            ),
          ],
        ),
      );
}
