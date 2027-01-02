import 'dart:async';

import 'package:uuid/uuid.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/sync/dao/sync_dao.dart';
import '../../../../core/sync/offline_writer.dart';
import '../../../../core/sync/record_cache.dart';
import '../../domain/entities/reminder.dart';
import '../../domain/repositories/reminder_repository.dart';
import '../datasources/reminder_remote_datasource.dart';
import '../services/reminder_notification_scheduler.dart';
import '../../domain/requests/create_reminder_request.dart';
import '../../domain/requests/update_reminder_request.dart';
import '../../../../core/locale/app_text.dart';

class ReminderRepositoryImpl implements ReminderRepository {
  static const _type = 'reminder';

  final ReminderRemoteDataSource _remoteDataSource;
  final ReminderNotificationScheduler _scheduler;
  final OfflineWriter _writer;
  final RecordCache _cache;

  ReminderRepositoryImpl(this._remoteDataSource, this._scheduler, this._writer, this._cache);

  @override
  Future<List<Reminder>> getReminders() async {
    await _writer.flush();

    try {
      final fetched = await _remoteDataSource.getReminders();
      await _cache.replaceAll(_type, fetched.map((r) => r.toJson()));
    } on AppException catch (e) {
      if (!e.isOffline) rethrow;
      if (await _cache.readKnown(_type) == null) rethrow;
    }

    final reminders = await getSavedReminders() ?? const <Reminder>[];

    // Mọi thao tác thêm/sửa/xoá đều đọc lại danh sách, nên đặt lịch ở đây là đủ. Không chờ:
    // lần đầu có hộp xin quyền, chờ thì danh sách không hiện cho tới khi người dùng trả lời.
    unawaited(_scheduler.sync(reminders));
    return reminders;
  }

  @override
  Future<List<Reminder>?> getSavedReminders() async {
    final now = DateTime.now();
    return (await _cache.readKnown(_type))?.map((json) => Reminder.fromJson(json).asOf(now)).toList()
      ?..sort((a, b) => a.remindAt.compareTo(b.remindAt));
  }

  @override
  Future<Reminder> createReminder(CreateReminderRequest request) {
    final id = const Uuid().v4();
    final withId = request.withId(id);

    return _writer.write(
      entityType: _type,
      entityId: id,
      action: SyncActionType.create,
      payload: withId.toJson(),
      online: () => _remoteDataSource.createReminder(withId),
      offline: () => _saveLocally(Reminder(
        id: id,
        title: request.title.trim(),
        message: request.message,
        reminderType: request.reminderType ?? 5,
        reminderTypeName: Reminder.typeNameOf(request.reminderType ?? 5),
        relatedId: request.relatedId,
        remindAt: request.remindAt.toLocal(),
      )),
    );
  }

  @override
  Future<Reminder> updateReminder(String id, UpdateReminderRequest request) => _writer.write(
        entityType: _type,
        entityId: id,
        action: SyncActionType.update,
        payload: request.toJson(),
        online: () => _remoteDataSource.updateReminder(id, request),
        offline: () async {
          final current = await _cache.find(_type, id);
          if (current == null) throw AppException(appText.reminderNotFound);
          return _saveLocally(Reminder.fromJson({...current, ...request.toJson()}));
        },
      );

  Future<Reminder> _saveLocally(Reminder reminder) async {
    await _cache.putUnsynced(_type, reminder.toJson());
    return reminder.asOf(DateTime.now());
  }

  @override
  Future<void> deleteReminder(String id) => _writer.write<void>(
        entityType: _type,
        entityId: id,
        action: SyncActionType.delete,
        online: () => _remoteDataSource.deleteReminder(id),
        offline: () => _cache.markDeleted(_type, id),
      );
}
