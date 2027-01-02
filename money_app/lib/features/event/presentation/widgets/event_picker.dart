import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/full_screen_sheet.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/event.dart';
import '../pages/event_form_page.dart';
import 'event_labels.dart';
import '../../../../core/utils/category_icon_set.dart';
import '../../../../core/widgets/app_icon_tile.dart';

/// Chọn sự kiện cho một giao dịch, hoặc tạo mới ngay tại đây. Null = đóng mà không chọn.
Future<Event?> showEventPicker(
  BuildContext context, {
  required List<Event> events,
  Event? selected,
  bool allowCreate = true,
}) async {
  final l10n = AppLocalizations.of(context)!;

  final choice = await showModalBottomSheet<(Event?,)>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppTheme.cardColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                l10n.eventChoose,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final event in events)
                    ListTile(
                      leading: const AppIconTile(AppIcon.event, size: 36),
                      title: Text(event.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text([eventDates(l10n, event), ?eventOwner(l10n, event)].join(' • ')),
                      trailing: event.id == selected?.id
                          ? Icon(Icons.check, color: AppTheme.primaryColor)
                          : null,
                      onTap: () => Navigator.pop(ctx, (event,)),
                    ),
                  if (allowCreate) ListTile(
                    leading: Icon(Icons.add_circle_outline, color: AppTheme.primaryColor),
                    title: Text(l10n.eventAdd, style: TextStyle(color: AppTheme.primaryColor)),
                    onTap: () => Navigator.pop(ctx, (null,)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  if (choice == null || !context.mounted) return null;
  return choice.$1 ??
      await showFullScreenSheet<Event>(context: context, builder: (_) => const EventFormPage());
}
