import '../../../l10n/app_localizations.dart';

/// "hôm nay", "sau 3 ngày" hoặc "quá hạn 2 ngày".
String billWhen(AppLocalizations l10n, int daysUntilDue) =>
    daysUntilDue < 0 ? l10n.billOverdueDays(-daysUntilDue) : l10n.creditDueWhen(daysUntilDue);
