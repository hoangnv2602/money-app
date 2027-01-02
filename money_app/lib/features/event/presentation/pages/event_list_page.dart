import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/full_screen_sheet.dart';
import '../../../../core/widgets/status_view.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/event.dart';
import '../cubit/event_cubit.dart';
import '../cubit/travel_mode_cubit.dart';
import '../widgets/event_labels.dart';
import '../widgets/event_totals_view.dart';
import 'event_detail_page.dart';
import 'event_form_page.dart';
import '../../../../core/utils/category_icon_set.dart';
import '../../../../core/widgets/app_icon_tile.dart';

class EventListPage extends StatefulWidget {
  const EventListPage({super.key});

  @override
  State<EventListPage> createState() => _EventListPageState();
}

class _EventListPageState extends State<EventListPage> {
  final _cubit = sl<EventCubit>()..loadEvents();

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _create() async {
    final created = await showFullScreenSheet<Event>(
      context: context,
      builder: (_) => const EventFormPage(),
    );
    if (created != null && mounted) await _cubit.loadEvents();
  }

  Future<void> _open(Event event) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => EventDetailPage(event: event)),
    );
    if (mounted) await _cubit.loadEvents();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(l10n.events),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _create,
        icon: const Icon(Icons.add),
        label: Text(l10n.eventAdd),
      ),
      body: BlocBuilder<EventCubit, EventState>(
        bloc: _cubit,
        builder: (context, state) => switch (state) {
          EventLoaded(:final events, :final totals) =>
            events.isEmpty ? _buildEmpty(l10n) : _buildList(l10n, events, totals),
          EventError(:final message) => _buildError(l10n, message),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }

  Widget _buildError(AppLocalizations l10n, String message) => LoadError(
        title: l10n.eventLoadFailed,
        message: message,
        onRetry: _cubit.loadEvents,
      );

  Widget _buildEmpty(AppLocalizations l10n) => EmptyState(
        icon: AppIcon.event,
        title: l10n.eventEmpty,
        message: l10n.eventExplanation,
      );

  Widget _buildList(
    AppLocalizations l10n,
    List<Event> events,
    Map<String, EventTotals> totals,
  ) {
    final now = DateTime.now();
    final running = events.where((e) => !e.isFinished(now)).toList();
    final finished = events.where((e) => e.isFinished(now)).toList();

    return RefreshIndicator(
      onRefresh: _cubit.loadEvents,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        // Chừa chỗ cho nút Thêm, không thì nó che dòng cuối.
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        children: [
          for (final (title, group) in [
            (l10n.eventRunning, running),
            (l10n.eventFinished, finished),
          ])
            if (group.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  l10n.sectionCount(title, group.length),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
              for (final event in group) _buildTile(l10n, event, totals[event.id] ?? const {}),
              const SizedBox(height: 8),
            ],
        ],
      ),
    );
  }

  Widget _buildTile(AppLocalizations l10n, Event event, EventTotals totals) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _open(event),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          event.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      BlocBuilder<TravelModeCubit, String?>(
                        bloc: sl<TravelModeCubit>(),
                        builder: (context, active) => active == event.id
                            ? Tooltip(
                                message: '${l10n.travelMode}: ${l10n.travelModeOn}',
                                child: const AppIconTile(AppIcon.flight, size: 22),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [eventDates(l10n, event), ?eventOwner(l10n, event)].join(' • '),
                    style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 10),
                  EventTotalsView(totals: totals),
                ],
              ),
            ),
          ),
        ),
      );
}
