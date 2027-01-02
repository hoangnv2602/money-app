import '../entities/event.dart';
import '../requests/create_event_request.dart';
import '../requests/update_event_request.dart';

abstract class EventRepository {
  /// Bắt đầu gần nhất trước. Mất mạng thì trả bản lưu trong máy.
  Future<List<Event>> getEvents();

  /// Chỉ đọc bản lưu trong máy, không chờ mạng.
  Future<List<Event>> getLocalEvents();

  /// Bản lưu trong máy để hiện ngay trong lúc hỏi server; null khi máy chưa từng tải.
  Future<List<Event>?> getSavedEvents();

  Future<Event> createEvent(CreateEventRequest request);
  Future<Event> updateEvent(String id, UpdateEventRequest request);

  /// Giao dịch của sự kiện vẫn còn, chỉ thôi gắn với nó.
  Future<void> deleteEvent(String id);
}
