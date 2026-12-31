import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/utils/calendar_date.dart';
import '../../../../l10n/app_localizations.dart';

class DebtDueLabel extends StatelessWidget {
  final DateTime dueDate;

  const DebtDueLabel({super.key, required this.dueDate});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final days = CalendarDate.daysBetween(DateTime.now(), dueDate);

    return Text(
      switch (days) {
        < 0 => l10n.debtOverdue(-days),
        0 => l10n.debtDueToday,
        _ => l10n.debtDueOn(AppDateFormat.date(dueDate)),
      },
      style: TextStyle(
        fontSize: 12,
        color: days < 0
            ? AppTheme.errorColor
            : days <= 3
                ? AppTheme.warningColor
                : AppTheme.textSecondary,
      ),
    );
  }
}
