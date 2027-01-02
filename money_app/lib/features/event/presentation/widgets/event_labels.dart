import '../../../../core/utils/app_date_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/event.dart';

/// "Của An" ở sự kiện người khác chia sẻ; null khi của mình.
String? eventOwner(AppLocalizations l10n, Event event) => switch (event.ownerName) {
      final name? when name.isNotEmpty => l10n.walletOfOwner(name),
      _ => null,
    };

String eventDates(AppLocalizations l10n, Event event) {
  final start = AppDateFormat.date(event.startDate);
  final end = event.endDate;
  return end == null ? l10n.eventFromDate(start) : '$start – ${AppDateFormat.date(end)}';
}
