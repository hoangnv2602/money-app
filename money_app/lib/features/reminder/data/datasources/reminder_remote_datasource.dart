import '../../../../core/network/api_service.dart';
import '../../domain/entities/reminder.dart';
import '../../domain/requests/create_reminder_request.dart';
import '../../domain/requests/update_reminder_request.dart';

abstract class ReminderRemoteDataSource {
  Future<List<Reminder>> getReminders();
  Future<Reminder> createReminder(CreateReminderRequest request);
  Future<Reminder> updateReminder(String id, UpdateReminderRequest request);
  Future<void> deleteReminder(String id);
}

class ReminderRemoteDataSourceImpl implements ReminderRemoteDataSource {
  final ApiService _apiService;

  ReminderRemoteDataSourceImpl(this._apiService);

  @override
  Future<List<Reminder>> getReminders() async {
    final response = await _apiService.get('/reminders');
    final list = response.data as List<dynamic>;
    return list.map((e) => Reminder.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<Reminder> createReminder(CreateReminderRequest request) async {
    final response = await _apiService.post('/reminders', data: request.toJson());
    return Reminder.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<Reminder> updateReminder(String id, UpdateReminderRequest request) async {
    final response = await _apiService.put('/reminders/$id', data: request.toJson());
    return Reminder.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteReminder(String id) async {
    await _apiService.delete('/reminders/$id');
  }
}
