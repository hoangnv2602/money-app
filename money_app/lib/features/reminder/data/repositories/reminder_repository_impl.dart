import '../../domain/entities/reminder.dart';
import '../../domain/repositories/reminder_repository.dart';
import '../datasources/reminder_remote_datasource.dart';
import '../../domain/requests/create_reminder_request.dart';
import '../../domain/requests/update_reminder_request.dart';

class ReminderRepositoryImpl implements ReminderRepository {
  final ReminderRemoteDataSource _remoteDataSource;

  ReminderRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<Reminder>> getReminders() => _remoteDataSource.getReminders();

  @override
  Future<Reminder> createReminder(CreateReminderRequest request) =>
      _remoteDataSource.createReminder(request);

  @override
  Future<Reminder> updateReminder(String id, UpdateReminderRequest request) =>
      _remoteDataSource.updateReminder(id, request);

  @override
  Future<void> deleteReminder(String id) => _remoteDataSource.deleteReminder(id);
}
