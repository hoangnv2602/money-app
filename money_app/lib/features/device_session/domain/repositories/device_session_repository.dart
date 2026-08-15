import '../entities/device_session.dart';

/// Repository interface for device session operations
abstract class DeviceSessionRepository {
  /// Get all active sessions for current user
  Future<List<DeviceSession>> getActiveSessions();

  /// Get current device session
  Future<DeviceSession?> getCurrentSession();

  /// Register a new device session
  Future<DeviceSession> registerSession({
    required String deviceId,
    required String deviceName,
    required String platform,
    String? appVersion,
    String? pushToken,
  });

  /// Update session activity
  Future<void> updateSessionActivity(String sessionId);

  /// Update push token for current device
  Future<void> updatePushToken(String sessionId, String pushToken);

  /// Revoke a specific session
  Future<void> revokeSession(String sessionId);

  /// Revoke all sessions except current
  Future<void> revokeAllOtherSessions();

  /// Delete a session
  Future<void> deleteSession(String sessionId);

  /// Get session by ID
  Future<DeviceSession?> getSession(String sessionId);

  /// Sync sessions from server
  Future<void> syncSessions();

  /// Check if this is a new login (from another device)
  Future<bool> isNewLogin(String deviceId);
}

/// Repository interface for notifications
abstract class NotificationRepository {
  /// Get all notifications for current user
  Future<List<AppNotification>> getNotifications({int? limit, int? offset});

  /// Get unread notification count
  Future<int> getUnreadCount();

  /// Get notification by ID
  Future<AppNotification?> getNotification(String id);

  /// Mark notification as read
  Future<void> markAsRead(String id);

  /// Mark all notifications as read
  Future<void> markAllAsRead();

  /// Dismiss/dismiss notification
  Future<void> dismissNotification(String id);

  /// Delete notification
  Future<void> deleteNotification(String id);

  /// Clear all notifications
  Future<void> clearAllNotifications();

  /// Save notification to local database
  Future<void> saveNotification(AppNotification notification);

  /// Get notifications stream (for real-time updates)
  Stream<List<AppNotification>> watchNotifications();

  /// Sync notifications from server
  Future<void> syncNotifications();
}
