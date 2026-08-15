import '../../domain/entities/device_session.dart';
import '../../domain/entities/notification.dart';
import '../../domain/repositories/device_session_repository.dart';
import '../datasources/device_session_local_datasource.dart';
import '../datasources/device_session_remote_datasource.dart';
import '../datasources/notification_local_datasource.dart';

/// Implementation of DeviceSessionRepository
class DeviceSessionRepositoryImpl implements DeviceSessionRepository {
  final DeviceSessionLocalDataSource _localDataSource;
  final DeviceSessionRemoteDataSource _remoteDataSource;
  final String _userId;

  DeviceSessionRepositoryImpl({
    required DeviceSessionLocalDataSource localDataSource,
    required DeviceSessionRemoteDataSource remoteDataSource,
    required String userId,
  })  : _localDataSource = localDataSource,
        _remoteDataSource = remoteDataSource,
        _userId = userId;

  @override
  Future<List<DeviceSession>> getActiveSessions() async {
    // Always read from local first (offline-first)
    try {
      final localSessions = await _localDataSource.getActiveSessions(_userId);
      if (localSessions.isNotEmpty) {
        return localSessions;
      }
    } catch (_) {
      // Local failed, try remote
    }

    // Fetch from remote
    try {
      final remoteSessions = await _remoteDataSource.getActiveSessions();
      final sessions = remoteSessions.map((dto) => dto.toEntity()).toList();

      // Save to local
      for (final session in sessions) {
        await _localDataSource.upsertSession(session);
      }

      return sessions;
    } catch (e) {
      // If remote also fails, return empty list
      return [];
    }
  }

  @override
  Future<DeviceSession?> getCurrentSession() async {
    final deviceId = await _localDataSource.getCurrentDeviceId();
    return _localDataSource.getCurrentSession(_userId, deviceId);
  }

  @override
  Future<DeviceSession> registerSession({
    required String deviceId,
    required String deviceName,
    required String platform,
    String? appVersion,
    String? pushToken,
  }) async {
    // Register on server
    final dto = await _remoteDataSource.registerDevice(
      RegisterDeviceDto(
        deviceId: deviceId,
        deviceName: deviceName,
        platform: platform,
        appVersion: appVersion,
        pushToken: pushToken,
      ),
    );

    final session = dto.toEntity();

    // Save to local
    await _localDataSource.upsertSession(session);

    return session;
  }

  @override
  Future<void> updateSessionActivity(String sessionId) async {
    await _localDataSource.updateActivity(sessionId);
  }

  @override
  Future<void> updatePushToken(String sessionId, String pushToken) async {
    await _localDataSource.updatePushToken(sessionId, pushToken);
  }

  @override
  Future<void> revokeSession(String sessionId) async {
    // Revoke on server
    await _remoteDataSource.revokeSession(sessionId);

    // Update local
    await _localDataSource.revokeSession(sessionId);
  }

  @override
  Future<void> revokeAllOtherSessions() async {
    // Revoke on server
    await _remoteDataSource.revokeAllOtherSessions();

    // Update local
    final currentDeviceId = await _localDataSource.getCurrentDeviceId();
    await _localDataSource.revokeAllExcept(_userId, currentDeviceId);
  }

  @override
  Future<void> deleteSession(String sessionId) async {
    await _remoteDataSource.deleteSession(sessionId);
    await _localDataSource.deleteSession(sessionId);
  }

  @override
  Future<DeviceSession?> getSession(String sessionId) async {
    return _localDataSource.getSession(sessionId);
  }

  @override
  Future<void> syncSessions() async {
    try {
      final remoteSessions = await _remoteDataSource.getActiveSessions();

      for (final dto in remoteSessions) {
        await _localDataSource.upsertSession(dto.toEntity());
      }
    } catch (e) {
      // Silently fail on sync error
    }
  }

  @override
  Future<bool> isNewLogin(String deviceId) async {
    final currentDeviceId = await _localDataSource.getCurrentDeviceId();
    return deviceId != currentDeviceId;
  }
}

/// Implementation of NotificationRepository
class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationLocalDataSource _localDataSource;
  final NotificationRemoteDataSource _remoteDataSource;
  final String _userId;

  NotificationRepositoryImpl({
    required NotificationLocalDataSource localDataSource,
    required NotificationRemoteDataSource remoteDataSource,
    required String userId,
  })  : _localDataSource = localDataSource,
        _remoteDataSource = remoteDataSource,
        _userId = userId;

  @override
  Future<List<AppNotification>> getNotifications({int? limit, int? offset}) async {
    // Read from local only (offline-first)
    return _localDataSource.getNotifications(
      _userId,
      limit: limit,
      offset: offset,
    );
  }

  @override
  Future<int> getUnreadCount() async {
    return _localDataSource.getUnreadCount(_userId);
  }

  @override
  Future<AppNotification?> getNotification(String id) async {
    return _localDataSource.getNotification(id);
  }

  @override
  Future<void> markAsRead(String id) async {
    await _remoteDataSource.markAsRead(id);
    await _localDataSource.markAsRead(id);
  }

  @override
  Future<void> markAllAsRead() async {
    await _remoteDataSource.markAllAsRead();
    await _localDataSource.markAllAsRead(_userId);
  }

  @override
  Future<void> dismissNotification(String id) async {
    await _localDataSource.dismissNotification(id);
  }

  @override
  Future<void> deleteNotification(String id) async {
    await _remoteDataSource.deleteNotification(id);
    await _localDataSource.deleteNotification(id);
  }

  @override
  Future<void> clearAllNotifications() async {
    await _localDataSource.clearAll(_userId);
  }

  @override
  Future<void> saveNotification(AppNotification notification) async {
    await _localDataSource.upsertNotification(notification);
  }

  @override
  Stream<List<AppNotification>> watchNotifications() {
    return _localDataSource.watchNotifications(_userId);
  }

  @override
  Future<void> syncNotifications() async {
    try {
      final remoteNotifications = await _remoteDataSource.getNotifications();

      for (final dto in remoteNotifications) {
        await _localDataSource.upsertNotification(dto.toEntity());
      }
    } catch (e) {
      // Silently fail on sync error
    }
  }
}