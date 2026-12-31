import '../../../../core/utils/app_date_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/event.dart';

String eventDates(AppLocalizations l10n, Event event) {
  final start = AppDateFormat.date(event.startDate);
  final end = event.endDate;
  return end == null ? l10n.eventFromDate(start) : '$start – ${AppDateFormat.date(end)}';
}
