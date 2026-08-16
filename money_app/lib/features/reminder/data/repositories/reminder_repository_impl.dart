import '../../domain/entities/reminder.dart';
import '../../domain/repositories/reminder_repository.dart';
import '../datasources/reminder_remote_datasource.dart';

class ReminderRepositoryImpl implements ReminderRepository {
  final ReminderRemoteDataSource _remoteDataSource;

  ReminderRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<Reminder>> getReminders() => _remoteDataSource.getReminders();

  @override
  Future<Reminder> createReminder(Map<String, dynamic> data) =>
      _remoteDataSource.createReminder(data);

  @override
  Future<Reminder> updateReminder(String id, Map<String, dynamic> data) =>
      _remoteDataSource.updateReminder(id, data);

  @override
  Future<void> deleteReminder(String id) => _remoteDataSource.deleteReminder(id);
}
