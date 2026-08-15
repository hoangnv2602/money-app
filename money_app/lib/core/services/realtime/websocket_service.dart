import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../services/connectivity_service.dart';

/// Event types for realtime connection
enum RealtimeEventType {
  connected,
  disconnected,
  error,
  sessionNew,
  sessionRevoked,
  notification,
  deviceUpdate,
}

/// Base class for realtime events
class RealtimeEvent {
  final RealtimeEventType type;
  final Map<String, dynamic>? data;
  final DateTime timestamp;

  RealtimeEvent({
    required this.type,
    this.data,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

/// WebSocket connection status
enum WebSocketStatus { disconnected, connecting, connected, reconnecting }

/// Service for maintaining WebSocket connection
class WebSocketService {
  final Dio _dio;
  final ConnectivityService _connectivityService;
  final Logger _logger;

  String? _baseUrl;
  String? _authToken;
  WebSocket? _socket;
  Timer? _reconnectTimer;
  Timer? _heartbeatTimer;
  int _reconnectAttempts = 0;
  static const int _maxReconnectAttempts = 5;
  static const Duration _reconnectDelay = Duration(seconds: 3);

  WebSocketStatus _status = WebSocketStatus.disconnected;
  final StreamController<RealtimeEvent> _eventController = StreamController.broadcast();
  final StreamController<WebSocketStatus> _statusController = StreamController.broadcast();

  WebSocketService({
    required Dio dio,
    required ConnectivityService connectivityService,
    required Logger logger,
  })  : _dio = dio,
        _connectivityService = connectivityService,
        _logger = logger {
    // Listen to connectivity changes
    _connectivityService.connectionStream.listen(_onConnectivityChanged);
  }

  /// Current connection status
  WebSocketStatus get status => _status;

  /// Stream of realtime events
  Stream<RealtimeEvent> get events => _eventController.stream;

  /// Stream of connection status
  Stream<WebSocketStatus> get statusStream => _statusController.stream;

  /// Initialize WebSocket connection
  Future<void> initialize({
    required String baseUrl,
    required String authToken,
  }) async {
    _baseUrl = baseUrl;
    _authToken = authToken;

    await _connect();
  }

  /// Connect to WebSocket server
  Future<void> _connect() async {
    if (_status == WebSocketStatus.connecting) return;
    if (_baseUrl == null || _authToken == null) return;

    _updateStatus(WebSocketStatus.connecting);
    _logger.d('WebSocketService: Connecting to $_baseUrl');

    try {
      final wsUrl = _buildWebSocketUrl();
      _socket = WebSocket.connect(wsUrl);

      _socket!.onOpen.listen((_) {
        _logger.i('WebSocketService: Connected');
        _reconnectAttempts = 0;
        _updateStatus(WebSocketStatus.connected);
        _startHeartbeat();
        _sendAuthMessage();
      });

      _socket!.onMessage.listen((message) {
        _handleMessage(message);
      });

      _socket!.onError.listen((error) {
        _logger.e('WebSocketService: Error', error);
        _handleDisconnect();
      });

      _socket!.onClose.listen((event) {
        _logger.w('WebSocketService: Closed ${event.code} ${event.reason}');
        _handleDisconnect();
      });
    } catch (e) {
      _logger.e('WebSocketService: Connection failed', e);
      _handleDisconnect();
    }
  }

  /// Build WebSocket URL with auth
  String _buildWebSocketUrl() {
    // Example: wss://api.example.com/ws?token=xxx
    return '$_baseUrl/ws?token=$_authToken';
  }

  /// Handle incoming WebSocket message
  void _handleMessage(dynamic message) {
    try {
      final data = jsonDecode(message as String) as Map<String, dynamic>;
      final eventType = data['type'] as String?;

      switch (eventType) {
        case 'new_login':
          _eventController.add(RealtimeEvent(
            type: RealtimeEventType.sessionNew,
            data: data,
          ));
          break;
        case 'session_revoked':
          _eventController.add(RealtimeEvent(
            type: RealtimeEventType.sessionRevoked,
            data: data,
          ));
          break;
        case 'notification':
          _eventController.add(RealtimeEvent(
            type: RealtimeEventType.notification,
            data: data,
          ));
          break;
        case 'device_update':
          _eventController.add(RealtimeEvent(
            type: RealtimeEventType.deviceUpdate,
            data: data,
          ));
          break;
        default:
          _logger.w('WebSocketService: Unknown event type: $eventType');
      }
    } catch (e) {
      _logger.e('WebSocketService: Failed to parse message', e);
    }
  }

  /// Handle disconnection
  void _handleDisconnect() {
    _updateStatus(WebSocketStatus.disconnected);
    _stopHeartbeat();
    _scheduleReconnect();
  }

  /// Schedule reconnection attempt
  void _scheduleReconnect() {
    if (_reconnectAttempts >= _maxReconnectAttempts) {
      _logger.w('WebSocketService: Max reconnect attempts reached');
      return;
    }

    _reconnectAttempts++;
    _updateStatus(WebSocketStatus.reconnecting);

    final delay = _reconnectDelay * _reconnectAttempts;
    _logger.i('WebSocketService: Reconnecting in ${delay.inSeconds}s (attempt $_reconnectAttempts)');

    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(delay, () {
      if (_connectivityService.isConnected) {
        _connect();
      }
    });
  }

  /// Handle connectivity change
  void _onConnectivityChanged(bool isConnected) {
    if (isConnected && _status == WebSocketStatus.disconnected) {
      _logger.i('WebSocketService: Connectivity restored, reconnecting');
      _reconnectAttempts = 0;
      _connect();
    } else if (!isConnected) {
      _logger.w('WebSocketService: Connectivity lost');
      _handleDisconnect();
    }
  }

  /// Send authentication message
  void _sendAuthMessage() {
    _send({
      'type': 'auth',
      'token': _authToken,
    });
  }

  /// Send message through WebSocket
  void _send(Map<String, dynamic> data) {
    if (_socket?.readyState == WebSocket.OPEN) {
      _socket!.add(jsonEncode(data));
    }
  }

  /// Start heartbeat timer
  void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _send({'type': 'ping'});
    });
  }

  /// Stop heartbeat timer
  void _stopHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }

  /// Update connection status
  void _updateStatus(WebSocketStatus status) {
    _status = status;
    _statusController.add(status);
  }

  /// Disconnect WebSocket
  void disconnect() {
    _reconnectTimer?.cancel();
    _stopHeartbeat();
    _socket?.close();
    _socket = null;
    _updateStatus(WebSocketStatus.disconnected);
  }

  /// Dispose resources
  void dispose() {
    disconnect();
    _eventController.close();
    _statusController.close();
  }
}