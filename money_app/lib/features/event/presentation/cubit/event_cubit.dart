import 'dart:async';

import 'package:equatable/equatable.dart';

import '../../../../core/cubit/safe_cubit.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/finance/finance_service.dart';
import '../../domain/entities/event.dart';
import '../../domain/repositories/event_repository.dart';

part 'event_state.dart';

class EventCubit extends SafeCubit<EventState> {
  final EventRepository _repository;
  final FinanceService _finance;
  late final StreamSubscription<void> _changes;

  EventCubit(this._repository, this._finance) : super(EventLoading()) {
    _changes = _finance.watchChanges().listen((_) => _refreshTotals());
  }

  Future<void> loadEvents() async {
    try {
      if (state is! EventLoaded) {
        if (await _repository.getSavedEvents() case final saved?) await _emitLoaded(saved);
      }
      await _emitLoaded(await _repository.getEvents());
    } catch (e) {
      emit(EventError(AppException.from(e).message));
    }
  }

  Future<void> _refreshTotals() async {
    if (state case EventLoaded(:final events)) await _emitLoaded(events);
  }

  Future<void> _emitLoaded(List<Event> events) async =>
      emit(EventLoaded(events, await totalsOf(_finance, events)));

  static Future<Map<String, EventTotals>> totalsOf(FinanceService finance, List<Event> events) =>
      finance.eventTotals(
        events.map((e) => e.id),
        sharedWallets: {
          for (final event in events)
            if (event.isShared) event.id: ?event.walletId,
        },
      );

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
