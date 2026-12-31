import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/full_screen_sheet.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/event.dart';
import '../cubit/event_cubit.dart';
import '../cubit/travel_mode_cubit.dart';
import '../widgets/event_labels.dart';
import '../widgets/event_totals_view.dart';
import 'event_detail_page.dart';
import 'event_form_page.dart';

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
        backgroundColor: AppTheme.cardColor,
        elevation: 0,
        title: Text(
          l10n.events,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        centerTitle: true,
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

  Widget _buildError(AppLocalizations l10n, String message) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off, size: 48, color: AppTheme.textSecondary),
            const SizedBox(height: 12),
            Text(l10n.eventLoadFailed, style: TextStyle(color: AppTheme.textPrimary)),
            const SizedBox(height: 4),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: _cubit.loadEvents, child: Text(l10n.retry)),
          ],
        ),
      );

  Widget _buildEmpty(AppLocalizations l10n) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.luggage_outlined, size: 64, color: AppTheme.textSecondary),
              const SizedBox(height: 16),
              Text(
                l10n.eventEmpty,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.eventExplanation,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textSecondary),
              ),
            ],
          ),
        ),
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
          borderRadius: BorderRadius.circular(12),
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
                                child: Icon(Icons.flight, size: 18, color: AppTheme.primaryColor),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    eventDates(l10n, event),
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
