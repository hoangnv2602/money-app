import '../entities/reminder.dart';

abstract class ReminderRepository {
  Future<List<Reminder>> getReminders();
  Future<Reminder> createReminder(Map<String, dynamic> data);
  Future<Reminder> updateReminder(String id, Map<String, dynamic> data);
  Future<void> deleteReminder(String id);
}
