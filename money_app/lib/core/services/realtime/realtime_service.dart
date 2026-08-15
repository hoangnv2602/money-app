import 'dart:async';
import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:logger/logger.dart';

import '../database/app_database.dart';
import '../sync/services/connectivity_service.dart';
import '../../features/device_session/data/datasources/notification_local_datasource.dart';
import '../../features/device_session/domain/entities/notification.dart';
import 'websocket_service.dart';
import 'notification_service.dart';

/// Event types for realtime service
enum RealtimeServiceEvent {
  connected,
  disconnected,
  newLoginDetected,
  sessionRevoked,
  notificationReceived,
  tokenRefreshed,
}

/// Configuration for realtime service
class RealtimeConfig {
  final String baseUrl;
  final Duration connectionTimeout;
  final Duration heartbeatInterval;
  final int maxReconnectAttempts;
  final Duration reconnectDelay;

  const RealtimeConfig({
    required this.baseUrl,
    this.connectionTimeout = const Duration(seconds: 30),
    this.heartbeatInterval = const Duration(seconds: 30),
    this.maxReconnectAttempts = 5,
    this.reconnectDelay = const Duration(seconds: 3),
  });
}

/// Main realtime service orchestrating WebSocket and FCM
class RealtimeService {
  final Dio _dio;
  final FlutterSecureStorage _secureStorage;
  final ConnectivityService _connectivityService;
  final WebSocketService _webSocketService;
  final NotificationService _notificationService;
  final NotificationLocalDataSource _notificationLocalDataSource;
  final Logger _logger;
  final RealtimeConfig _config;

  String? _authToken;
  String? _userId;
  bool _isInitialized = false;

  final StreamController<RealtimeServiceEvent> _eventController = StreamController.broadcast();
  final StreamController<Map<String, dynamic>> _newLoginController = StreamController.broadcast();
  final StreamController<String> _tokenRefreshController = StreamController.broadcast();

  RealtimeService({
    required Dio dio,
    required FlutterSecureStorage secureStorage,
    required ConnectivityService connectivityService,
    required WebSocketService webSocketService,
    required NotificationService notificationService,
    required NotificationLocalDataSource notificationLocalDataSource,
    required Logger logger,
    required RealtimeConfig config,
  })  : _dio = dio,
        _secureStorage = secureStorage,
        _connectivityService = connectivityService,
        _webSocketService = webSocketService,
        _notificationService = notificationService,
        _notificationLocalDataSource = notificationLocalDataSource,
        _logger = logger,
        _config = config;

  /// Stream of realtime service events
  Stream<RealtimeServiceEvent> get events => _eventController.stream;

  /// Stream of new login events (device info)
  Stream<Map<String, dynamic>> get newLoginEvents => _newLoginController.stream;

  /// Stream of token refresh events
  Stream<String> get tokenRefreshEvents => _tokenRefreshController.stream;

  /// Whether service is initialized
  bool get isInitialized => _isInitialized;

  /// Current connection status
  bool get isConnected => _webSocketService.status == WebSocketStatus.connected;

  /// Initialize the realtime service
  Future<void> initialize({
    required String authToken,
    required String userId,
  }) async {
    if (_isInitialized) return;

    _logger.i('RealtimeService: Initializing...');
    _authToken = authToken;
    _userId = userId;

    // Initialize WebSocket
    await _webSocketService.initialize(
      baseUrl: _config.baseUrl,
      authToken: authToken,
    );

    // Initialize notification service
    await _notificationService.initialize(
      onBackgroundMessage: _handleBackgroundMessage,
    );

    // Subscribe to user-specific topic
    await _notificationService.subscribeToTopic('user_$userId');

    // Set up event listeners
    _setupEventListeners();

    // Update push token on server
    await _updatePushToken();

    _isInitialized = true;
    _logger.i('RealtimeService: Initialized');
  }

  /// Set up event listeners for WebSocket and notifications
  void _setupEventListeners() {
    // WebSocket events
    _webSocketService.events.listen(_handleWebSocketEvent);
    _webSocketService.statusStream.listen(_handleStatusChange);

    // Notification events
    _notificationService.messages.listen(_handleNotificationMessage);
    _notificationService.tokenChanges.listen(_handleTokenChange);
    _notificationService.actions.listen(_handleNotificationAction);
  }

  /// Handle WebSocket realtime event
  void _handleWebSocketEvent(RealtimeEvent event) {
    switch (event.type) {
      case RealtimeEventType.sessionNew:
        _handleNewLogin(event.data);
        break;
      case RealtimeEventType.sessionRevoked:
        _handleSessionRevoked(event.data);
        break;
      case RealtimeEventType.notification:
        _handleRealtimeNotification(event.data);
        break;
      default:
        break;
    }
  }

  /// Handle WebSocket status change
  void _handleStatusChange(WebSocketStatus status) {
    switch (status) {
      case WebSocketStatus.connected:
        _eventController.add(RealtimeServiceEvent.connected);
        break;
      case WebSocketStatus.disconnected:
        _eventController.add(RealtimeServiceEvent.disconnected);
        break;
      default:
        break;
    }
  }

  /// Handle new login detected from another device
  void _handleNewLogin(Map<String, dynamic>? data) {
    if (data == null) return;

    _logger.i('RealtimeService: New login detected from ${data['device_name']}');

    // Create notification
    final notification = AppNotification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: _userId!,
      type: NotificationType.newLogin,
      title: 'Đăng nhập mới',
      body: 'Tài khoản của bạn đã được đăng nhập trên thiết bị khác: ${data['device_name']}',
      data: data,
      priority: NotificationPriority.high,
      relatedDeviceId: data['device_id'] as String?,
      createdAt: DateTime.now(),
    );

    // Save to local database
    _notificationLocalDataSource.upsertNotification(notification);

    // Emit event
    _eventController.add(RealtimeServiceEvent.newLoginDetected);
    _newLoginController.add(data);
  }

  /// Handle session revoked event
  void _handleSessionRevoked(Map<String, dynamic>? data) {
    if (data == null) return;

    _logger.w('RealtimeService: Session revoked');

    // Create notification
    final notification = AppNotification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: _userId!,
      type: NotificationType.sessionRevoked,
      title: 'Phiên bị thu hồi',
      body: 'Một phiên đăng nhập trên thiết bị khác đã bị thu hồi.',
      data: data,
      priority: NotificationPriority.high,
      createdAt: DateTime.now(),
    );

    // Save to local
    _notificationLocalDataSource.upsertNotification(notification);

    // Emit event
    _eventController.add(RealtimeServiceEvent.sessionRevoked);
  }

  /// Handle realtime notification from WebSocket
  void _handleRealtimeNotification(Map<String, dynamic>? data) {
    if (data == null) return;

    final notification = AppNotification(
      id: data['id'] as String? ?? DateTime.now().millisecondsSinceEpoch.toString(),
      userId: _userId!,
      type: NotificationType.values.firstWhere(
        (e) => e.name == data['type'],
        orElse: () => NotificationType.general,
      ),
      title: data['title'] as String? ?? 'Thông báo',
      body: data['body'] as String? ?? '',
      data: data['data'] as Map<String, dynamic>?,
      priority: NotificationPriority.values.firstWhere(
        (e) => e.name == data['priority'],
        orElse: () => NotificationPriority.normal,
      ),
      createdAt: DateTime.now(),
    );

    _notificationLocalDataSource.upsertNotification(notification);
    _eventController.add(RealtimeServiceEvent.notificationReceived);
  }

  /// Handle FCM notification message
  void _handleNotificationMessage(RemoteMessage message) {
    _logger.d('RealtimeService: FCM message received');

    // Check if this is a new login notification
    final data = message.data;
    if (data['type'] == 'new_login') {
      _handleNewLogin(data);
    } else {
      // Regular notification
      final notification = AppNotification(
        id: message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
        userId: _userId!,
        type: NotificationType.values.firstWhere(
          (e) => e.name == data['type'],
          orElse: () => NotificationType.general,
        ),
        title: message.notification?.title ?? 'Thông báo',
        body: message.notification?.body ?? '',
        data: data,
        priority: NotificationPriority.high,
        createdAt: DateTime.now(),
      );

      _notificationLocalDataSource.upsertNotification(notification);
      _eventController.add(RealtimeServiceEvent.notificationReceived);
    }
  }

  /// Handle notification action
  void _handleNotificationAction(NotificationAction action) {
    _logger.d('RealtimeService: Notification action: $action');
    // Handle actions like view devices, logout, etc.
  }

  /// Handle FCM token change
  void _handleTokenChange(String newToken) {
    _logger.i('RealtimeService: FCM token refreshed');
    _updatePushToken();
    _tokenRefreshController.add(newToken);
    _eventController.add(RealtimeServiceEvent.tokenRefreshed);
  }

  /// Handle background message
  void _handleBackgroundMessage(RemoteMessage message) {
    _logger.d('RealtimeService: Background message received');
    _handleNotificationMessage(message);
  }

  /// Update push token on server
  Future<void> _updatePushToken() async {
    final token = _notificationService.fcmToken;
    if (token == null) return;

    try {
      await _dio.patch(
        '/devices/push-token',
        data: {
          'user_id': _userId,
          'fcm_token': token,
        },
      );
      _logger.i('RealtimeService: Push token updated on server');
    } catch (e) {
      _logger.e('RealtimeService: Failed to update push token', e);
    }
  }

  /// Force reconnect
  Future<void> reconnect() async {
    _logger.i('RealtimeService: Reconnecting...');
    await _webSocketService.disconnect();
    if (_authToken != null) {
      await _webSocketService.initialize(
        baseUrl: _config.baseUrl,
        authToken: _authToken!,
      );
    }
  }

  /// Disconnect
  void disconnect() {
    _logger.i('RealtimeService: Disconnecting');
    _webSocketService.disconnect();
  }

  /// Dispose
  void dispose() {
    _eventController.close();
    _newLoginController.close();
    _tokenRefreshController.close();
    _webSocketService.dispose();
    _notificationService.dispose();
  }
}