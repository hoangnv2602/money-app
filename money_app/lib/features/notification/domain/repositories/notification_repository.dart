import '../entities/app_notification.dart';

abstract class NotificationRepository {
  /// Bản tải lần trước còn trong máy, null là chưa từng tải.
  Future<List<AppNotification>?> getSavedNotifications();

  /// Mới nhất trước. Mất mạng thì trả bản đã tải lần trước.
  Future<List<AppNotification>> getNotifications();

  /// Đánh dấu đã đọc mọi thông báo trong [shown]; cái tới sau đó vẫn là chưa đọc.
  Future<void> markRead(List<AppNotification> shown);
}
