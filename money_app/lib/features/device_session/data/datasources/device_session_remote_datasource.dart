import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_service.dart';
import '../dto/device_session_dto.dart';
import '../dto/notification_dto.dart';

/// Remote data source for device sessions
/// Uses API endpoints from api_endpoints.dart
class DeviceSessionRemoteDataSource {
  final ApiService _apiService;

  DeviceSessionRemoteDataSource(this._apiService);

  /// Register a new device session
  /// POST /api/v1/devices/register
  Future<DeviceSessionDto> registerDevice(RegisterDeviceDto dto) async {
    final response = await _apiService.post(
      DeviceEndpoints.register,
      data: dto.toJson(),
    );
    return DeviceSessionDto.fromJson(response.data);
  }

  /// Update device activity (heartbeat)
  /// PATCH /api/v1/devices/activity
  Future<void> updateActivity(UpdateActivityDto dto) async {
    await _apiService.patch(
      DeviceEndpoints.updateActivity,
      data: dto.toJson(),
    );
  }

  /// Get all active sessions for current user
  /// GET /api/v1/devices/sessions
  Future<List<DeviceSessionDto>> getActiveSessions() async {
    final response = await _apiService.get(DeviceEndpoints.sessions);
    final List<dynamic> data = response.data['sessions'] ?? [];
    return data.map((e) => DeviceSessionDto.fromJson(e)).toList();
  }

  /// Revoke a specific session
  /// POST /api/v1/devices/revoke
  Future<void> revokeSession(String sessionId, {String? reason}) async {
    await _apiService.post(
      DeviceEndpoints.revoke,
      data: {'session_id': sessionId, if (reason != null) 'reason': reason},
    );
  }

  /// Revoke all other sessions except current
  /// POST /api/v1/devices/revoke-all
  Future<void> revokeAllOtherSessions() async {
    await _apiService.post(DeviceEndpoints.revokeAll);
  }

  /// Delete a session permanently
  /// DELETE /api/v1/devices/sessions/{sessionId}
  Future<void> deleteSession(String sessionId) async {
    await _apiService.delete(DeviceEndpoints.session(sessionId));
  }

  /// Update FCM push token for device
  /// PATCH /api/v1/devices/push-token
  Future<void> updatePushToken(String deviceId, String pushToken) async {
    await _apiService.patch(
      DeviceEndpoints.updatePushToken,
      data: {'device_id': deviceId, 'push_token': pushToken},
    );
  }
}

/// Remote data source for notifications
/// Uses API endpoints from api_endpoints.dart
class NotificationRemoteDataSource {
  final ApiService _apiService;

  NotificationRemoteDataSource(this._apiService);

  /// Get notifications from server with pagination
  /// GET /api/v1/notifications?limit=50&offset=0
  Future<List<NotificationDto>> getNotifications({int? limit, int? offset}) async {
    final response = await _apiService.get(
      NotificationEndpoints.list,
      queryParameters: {
        if (limit != null) 'limit': limit,
        if (offset != null) 'offset': offset,
      },
    );
    final List<dynamic> data = response.data['notifications'] ?? [];
    return data.map((e) => NotificationDto.fromJson(e)).toList();
  }

  /// Get unread notification count
  /// GET /api/v1/notifications/unread-count
  Future<int> getUnreadCount() async {
    final response = await _apiService.get(NotificationEndpoints.unreadCount);
    return response.data['count'] as int? ?? 0;
  }

  /// Mark a notification as read
  /// PATCH /api/v1/notifications/{id}/read
  Future<void> markAsRead(String id) async {
    await _apiService.patch(NotificationEndpoints.markRead(id));
  }

  /// Mark all notifications as read
  /// PATCH /api/v1/notifications/read-all
  Future<void> markAllAsRead() async {
    await _apiService.patch(NotificationEndpoints.readAll);
  }

  /// Delete a notification
  /// DELETE /api/v1/notifications/{id}
  Future<void> deleteNotification(String id) async {
    await _apiService.delete(NotificationEndpoints.delete(id));
  }

  /// Register FCM token with server
  /// POST /api/v1/notifications/fcm/register
  Future<void> registerFcmToken(String token) async {
    await _apiService.post(
      NotificationEndpoints.fcmRegister,
      data: {'fcm_token': token},
    );
  }

  /// Unregister FCM token from server
  /// DELETE /api/v1/notifications/fcm/{token}
  Future<void> unregisterFcmToken(String token) async {
    await _apiService.delete(NotificationEndpoints.unregisterFcm(token));
  }
}