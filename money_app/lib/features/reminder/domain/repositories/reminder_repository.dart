import '../entities/reminder.dart';
import '../requests/create_reminder_request.dart';
import '../requests/update_reminder_request.dart';

abstract class ReminderRepository {
  Future<List<Reminder>> getReminders();
  Future<Reminder> createReminder(CreateReminderRequest request);
  Future<Reminder> updateReminder(String id, UpdateReminderRequest request);
  Future<void> deleteReminder(String id);
}
