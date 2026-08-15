import 'dart:async';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:logger/logger.dart';

import '../../../features/device_session/domain/entities/device_session.dart';
import '../../../features/device_session/domain/entities/notification.dart';
import '../../../features/device_session/domain/repositories/device_session_repository.dart';
import '../websocket_service.dart';
import '../notification_service.dart';

/// Event types for session manager
enum SessionEvent {
  newLogin,
  sessionRevoked,
  sessionUpdated,
  connectionChanged,
}

/// Session manager for coordinating multi-device sessions
class SessionManager {
  final DeviceSessionRepository _sessionRepository;
  final NotificationRepository _notificationRepository;
  final RealtimeService _realtimeService;
  final DeviceSessionService _deviceSessionService;
  final Logger _logger;

  String? _userId;
  bool _isInitialized = false;

  final StreamController<SessionEvent> _eventController = StreamController.broadcast();
  final StreamController<DeviceSession> _currentSessionController = StreamController.broadcast();

  SessionManager({
    required DeviceSessionRepository sessionRepository,
    required NotificationRepository notificationRepository,
    required RealtimeService realtimeService,
    required DeviceSessionService deviceSessionService,
    required Logger logger,
  })  : _sessionRepository = sessionRepository,
        _notificationRepository = notificationRepository,
        _realtimeService = realtimeService,
        _deviceSessionService = deviceSessionService,
        _logger = logger {
    _setupRealtimeListeners();
  }

  /// Stream of session events
  Stream<SessionEvent> get events => _eventController.stream;

  /// Stream of current session changes
  Stream<DeviceSession> get currentSessionChanges => _currentSessionController.stream;

  /// Whether manager is initialized
  bool get isInitialized => _isInitialized;

  /// Current user ID
  String? get userId => _userId;

  /// Initialize session manager for a user
  Future<void> initialize(String userId) async {
    if (_isInitialized) return;

    _logger.i('SessionManager: Initializing for user $userId');
    _userId = userId;

    // Initialize realtime service
    await _realtimeService.initialize(
      authToken: await _getAuthToken(),
      userId: userId,
    );

    // Register current device
    await _registerCurrentDevice();

    // Sync sessions from server
    await _sessionRepository.syncSessions();

    // Update current session
    await updateCurrentSessionActivity();

    _isInitialized = true;
    _logger.i('SessionManager: Initialized');
  }

  /// Set up listeners for realtime events
  void _setupRealtimeListeners() {
    // Listen for new login events from other devices
    _realtimeService.newLoginEvents.listen(_handleNewLoginEvent);

    // Listen for connection changes
    _realtimeService.events.listen((event) {
      if (event == RealtimeServiceEvent.connected ||
          event == RealtimeServiceEvent.disconnected) {
        _eventController.add(SessionEvent.connectionChanged);
      }
    });
  }

  /// Handle new login from another device
  void _handleNewLoginEvent(Map<String, dynamic> deviceInfo) {
    _logger.i('SessionManager: New login detected from ${deviceInfo['device_name']}');

    // Check if this is a new device (not current)
    if (deviceInfo['device_id'] == _deviceSessionService.getCurrentDeviceId()) {
      _logger.d('SessionManager: Ignoring own login event');
      return;
    }

    // Create and save notification
    final notification = AppNotification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: _userId!,
      type: NotificationType.newLogin,
      title: 'Đăng nhập mới',
      body: 'Tài khoản của bạn đã được đăng nhập trên thiết bị: ${deviceInfo['device_name']}',
      data: deviceInfo,
      priority: NotificationPriority.high,
      relatedDeviceId: deviceInfo['device_id'] as String?,
      createdAt: DateTime.now(),
    );

    _notificationRepository.saveNotification(notification);

    // Emit session event
    _eventController.add(SessionEvent.newLogin);
  }

  /// Register current device with the server
  Future<void> _registerCurrentDevice() async {
    final deviceInfo = await _deviceSessionService.getCurrentDeviceInfo();

    await _sessionRepository.registerSession(
      deviceId: deviceInfo.deviceId,
      deviceName: deviceInfo.deviceName,
      platform: deviceInfo.platform,
      appVersion: deviceInfo.appVersion,
      pushToken: _realtimeService.fcmToken,
    );

    _logger.i('SessionManager: Registered device ${deviceInfo.deviceId}');
  }

  /// Update current session activity
  Future<void> updateCurrentSessionActivity() async {
    final session = await _sessionRepository.getCurrentSession();
    if (session != null) {
      await _sessionRepository.updateSessionActivity(session.id);

      // Emit current session update
      final updatedSession = await _sessionRepository.getSession(session.id);
      if (updatedSession != null) {
        _currentSessionController.add(updatedSession);
      }
    }
  }

  /// Revoke a specific session
  Future<void> revokeSession(String sessionId) async {
    _logger.i('SessionManager: Revoking session $sessionId');
    await _sessionRepository.revokeSession(sessionId);
    _eventController.add(SessionEvent.sessionRevoked);
  }

  /// Revoke all other sessions
  Future<void> revokeAllOtherSessions() async {
    _logger.i('SessionManager: Revoking all other sessions');
    await _sessionRepository.revokeAllOtherSessions();
    _eventController.add(SessionEvent.sessionRevoked);
  }

  /// Get all active sessions
  Future<List<DeviceSession>> getActiveSessions() async {
    return _sessionRepository.getActiveSessions();
  }

  /// Get current device session
  Future<DeviceSession?> getCurrentSession() async {
    return _sessionRepository.getCurrentSession();
  }

  /// Watch active sessions (for real-time updates)
  Stream<List<DeviceSession>> watchActiveSessions() {
    return _sessionRepository.watchNotifications().asyncMap((_) async {
      return _sessionRepository.getActiveSessions();
    });
  }

  /// Update push token
  Future<void> updatePushToken(String token) async {
    final session = await _sessionRepository.getCurrentSession();
    if (session != null) {
      await _sessionRepository.updatePushToken(session.id, token);
    }
  }

  /// Check if this is a new login from another device
  Future<bool> isNewLoginFromOtherDevice(String deviceId) async {
    return _sessionRepository.isNewLogin(deviceId);
  }

  /// Get auth token from secure storage
  Future<String> _getAuthToken() async {
    // In real implementation, get from secure storage
    return '';
  }

  /// Handle app resumed
  Future<void> onAppResumed() async {
    _logger.d('SessionManager: App resumed');
    await _sessionRepository.syncSessions();
    await updateCurrentSessionActivity();
  }

  /// Handle app paused
  Future<void> onAppPaused() async {
    _logger.d('SessionManager: App paused');
    // No special handling needed
  }

  /// Clean up (on logout)
  Future<void> cleanup() async {
    _logger.i('SessionManager: Cleaning up');
    _realtimeService.disconnect();
    _isInitialized = false;
    _userId = null;
  }

  /// Dispose resources
  void dispose() {
    _eventController.close();
    _currentSessionController.close();
  }
}