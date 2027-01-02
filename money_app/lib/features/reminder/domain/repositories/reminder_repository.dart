import '../entities/reminder.dart';
import '../requests/create_reminder_request.dart';
import '../requests/update_reminder_request.dart';

abstract class ReminderRepository {
  Future<List<Reminder>> getReminders();

  /// Bản lưu trong máy để hiện ngay trong lúc hỏi server; null khi máy chưa từng tải.
  Future<List<Reminder>?> getSavedReminders();

  Future<Reminder> createReminder(CreateReminderRequest request);
  Future<Reminder> updateReminder(String id, UpdateReminderRequest request);
  Future<void> deleteReminder(String id);
}
