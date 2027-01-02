import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/sync/dao/sync_dao.dart';
import '../../../../core/sync/offline_writer.dart';
import '../../../../core/sync/record_cache.dart';
import '../../domain/entities/event.dart';
import '../../domain/repositories/event_repository.dart';
import '../../domain/requests/create_event_request.dart';
import '../../domain/requests/update_event_request.dart';
import '../datasources/event_remote_datasource.dart';

class EventRepositoryImpl implements EventRepository {
  static const _type = 'event';

  final EventRemoteDataSource _remote;
  final OfflineWriter _writer;
  final RecordCache _cache;
  final AppDatabase _database;

  EventRepositoryImpl(this._remote, this._writer, this._cache, this._database);

  @override
  Future<List<Event>> getEvents() async {
    await _writer.flush();

    try {
      final fetched = await _remote.getEvents();
      await _cache.replaceAll(_type, fetched.map((e) => e.toJson()));
    } on AppException catch (e) {
      if (!e.isOffline) rethrow;
      if (await _cache.readKnown(_type) == null) rethrow;
    }

    return getLocalEvents();
  }

  @override
  Future<List<Event>> getLocalEvents() async => await getSavedEvents() ?? [];

  @override
  Future<List<Event>?> getSavedEvents() async =>
      (await _cache.readKnown(_type))?.map(Event.fromJson).toList()
        ?..sort((a, b) => b.startDate.compareTo(a.startDate));

  @override
  Future<Event> createEvent(CreateEventRequest request) async {
    final id = const Uuid().v4();
    final withId = request.withId(id);
    final event = Event(
      id: id,
      name: request.name.trim(),
      startDate: request.startDate,
      endDate: request.endDate,
      walletId: request.walletId,
    );

    await _writer.write<void>(
      entityType: _type,
      entityId: id,
      action: SyncActionType.create,
      payload: withId.toJson(),
      online: () async {
        await _remote.createEvent(withId);
        await _cache.putSynced(_type, event.toJson());
      },
      offline: () => _cache.putUnsynced(_type, event.toJson()),
    );
    return event;
  }

  @override
  Future<Event> updateEvent(String id, UpdateEventRequest request) async {
    final event = Event(
      id: id,
      name: request.name.trim(),
      startDate: request.startDate,
      endDate: request.endDate,
      walletId: request.walletId,
    );

    await _writer.write<void>(
      entityType: _type,
      entityId: id,
      action: SyncActionType.update,
      payload: request.toJson(),
      online: () async {
        await _remote.updateEvent(id, request);
        await _cache.putSynced(_type, event.toJson());
      },
      offline: () => _cache.putUnsynced(_type, event.toJson()),
    );
    return event;
  }

  @override
  Future<void> deleteEvent(String id) async {
    await _writer.write<void>(
      entityType: _type,
      entityId: id,
      action: SyncActionType.delete,
      online: () async {
        await _remote.deleteEvent(id);
        await _cache.remove(_type, id);
      },
      offline: () => _cache.markDeleted(_type, id),
    );

    // Server cũng gỡ, nhưng thay đổi đó chỉ về máy ở lượt đồng bộ sau.
    await (_database.update(_database.transactionsTable)..where((t) => t.eventId.equals(id)))
        .write(const TransactionsTableCompanion(eventId: Value(null)));
  }
}
