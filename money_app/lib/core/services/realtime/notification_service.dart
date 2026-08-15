import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

import '../services/connectivity_service.dart';

/// Notification click action types
enum NotificationAction {
  viewDevices,
  logoutDevice,
  revokeSession,
  openNotification,
}

/// Background message handler type
typedef BackgroundMessageHandler = void Function(RemoteMessage message);

/// Service for handling FCM push notifications
class NotificationService {
  final FirebaseMessaging _messaging;
  final ConnectivityService _connectivityService;
  final Logger _logger;

  String? _fcmToken;
  bool _isInitialized = false;

  final StreamController<RemoteMessage> _messageController = StreamController.broadcast();
  final StreamController<String> _tokenController = StreamController.broadcast();
  final StreamController<NotificationAction> _actionController = StreamController.broadcast();

  BackgroundMessageHandler? _backgroundHandler;

  NotificationService({
    FirebaseMessaging? messaging,
    required ConnectivityService connectivityService,
    required Logger logger,
  })  : _messaging = messaging ?? FirebaseMessaging.instance,
        _connectivityService = connectivityService,
        _logger = logger;

  /// Stream of incoming messages
  Stream<RemoteMessage> get messages => _messageController.stream;

  /// Stream of FCM token changes
  Stream<String> get tokenChanges => _tokenController.stream;

  /// Stream of notification actions
  Stream<NotificationAction> get actions => _actionController.stream;

  /// Current FCM token
  String? get fcmToken => _fcmToken;

  /// Whether service is initialized
  bool get isInitialized => _isInitialized;

  /// Initialize FCM
  Future<void> initialize({
    bool requestPermission = true,
    BackgroundMessageHandler? onBackgroundMessage,
  }) async {
    if (_isInitialized) return;

    _logger.i('NotificationService: Initializing FCM...');

    _backgroundHandler = onBackgroundMessage;

    // Request permission (iOS only)
    if (requestPermission) {
      await _requestPermission();
    }

    // Set up message handlers
    await _setupMessageHandlers();

    // Get FCM token
    await _getToken();

    _isInitialized = true;
    _logger.i('NotificationService: Initialized with token: ${_fcmToken?.substring(0, 10)}...');
  }

  /// Request notification permission
  Future<bool> _requestPermission() async {
    try {
      final settings = await _messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      _logger.i('NotificationService: Permission status: ${settings.authorizationStatus}');
      return settings.authorizationStatus == AuthorizationStatus.authorized;
    } catch (e) {
      _logger.e('NotificationService: Failed to request permission', e);
      return false;
    }
  }

  /// Set up foreground and background message handlers
  Future<void> _setupMessageHandlers() async {
    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle when app opened from notification
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

    // Check if app was opened from notification (cold start)
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleInitialMessage(initialMessage);
    }
  }

  /// Handle foreground message
  void _handleForegroundMessage(RemoteMessage message) {
    _logger.d('NotificationService: Received foreground message: ${message.messageId}');
    _messageController.add(message);

    // Show local notification if app is in foreground
    _showLocalNotification(message);
  }

  /// Handle when app was opened from notification
  void _handleMessageOpenedApp(RemoteMessage message) {
    _logger.d('NotificationService: App opened from notification');
    _handleNotificationAction(message);
  }

  /// Handle initial message (cold start)
  void _handleInitialMessage(RemoteMessage message) {
    _logger.d('NotificationService: Cold start from notification');
    _handleNotificationAction(message);
  }

  /// Handle notification action
  void _handleNotificationAction(RemoteMessage message) {
    final data = message.data;
    final actionType = data['action'] as String?;

    switch (actionType) {
      case 'view_devices':
        _actionController.add(NotificationAction.viewDevices);
        break;
      case 'logout_device':
        _actionController.add(NotificationAction.logoutDevice);
        break;
      case 'revoke_session':
        _actionController.add(NotificationAction.revokeSession);
        break;
      default:
        _actionController.add(NotificationAction.openNotification);
    }

    // Also emit the message for processing
    _messageController.add(message);
  }

  /// Show local notification (for foreground messages)
  void _showLocalNotification(RemoteMessage message) {
    // In a real app, use flutter_local_notifications package
    // For now, we just emit the message to the stream
    _logger.d('NotificationService: Would show notification: ${message.notification?.title}');
  }

  /// Get FCM token
  Future<void> _getToken() async {
    try {
      _fcmToken = await _messaging.getToken();
      _logger.i('NotificationService: Got FCM token');
    } catch (e) {
      _logger.e('NotificationService: Failed to get FCM token', e);
    }

    // Listen for token refresh
    _messaging.onTokenRefresh.listen((newToken) {
      _logger.i('NotificationService: FCM token refreshed');
      _fcmToken = newToken;
      _tokenController.add(newToken);
    });
  }

  /// Subscribe to a topic
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
      _logger.i('NotificationService: Subscribed to topic: $topic');
    } catch (e) {
      _logger.e('NotificationService: Failed to subscribe to topic: $topic', e);
    }
  }

  /// Unsubscribe from a topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      _logger.i('NotificationService: Unsubscribed from topic: $topic');
    } catch (e) {
      _logger.e('NotificationService: Failed to unsubscribe from topic: $topic', e);
    }
  }

  /// Delete FCM token (on logout)
  Future<void> deleteToken() async {
    try {
      await _messaging.deleteToken();
      _fcmToken = null;
      _logger.i('NotificationService: FCM token deleted');
    } catch (e) {
      _logger.e('NotificationService: Failed to delete FCM token', e);
    }
  }

  /// Get count of unread notifications (iOS badge)
  Future<void> setBadgeCount(int count) async {
    try {
      await _messaging.setBadgeNumber(count);
    } catch (e) {
      _logger.e('NotificationService: Failed to set badge count', e);
    }
  }

  /// Dispose resources
  void dispose() {
    _messageController.close();
    _tokenController.close();
    _actionController.close();
  }
}

/// Mock implementation for non-Firebase environments
class MockNotificationService extends NotificationService {
  MockNotificationService({
    required super.connectivityService,
    required super.logger,
  });

  @override
  Future<void> initialize({
    bool requestPermission = true,
    BackgroundMessageHandler? onBackgroundMessage,
  }) async {
    _logger.i('NotificationService: Using mock implementation');
    _isInitialized = true;
  }

  @override
  Future<void> deleteToken() async {
    _logger.i('NotificationService: Mock deleteToken');
  }
}