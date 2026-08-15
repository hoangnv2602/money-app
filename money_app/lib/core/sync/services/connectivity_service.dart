import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:logger/logger.dart';

/// Service for monitoring network connectivity
class ConnectivityService {
  final Connectivity _connectivity;
  final Logger _logger;

  StreamController<bool>? _connectionStatusController;
  bool _isConnected = false;
  bool _isInitialized = false;

  // Connectivity result cache
  List<ConnectivityResult> _lastResult = [];

  ConnectivityService({Connectivity? connectivity, Logger? logger})
      : _connectivity = connectivity ?? Connectivity(),
        _logger = logger ?? Logger();

  /// Stream of connection status changes
  Stream<bool> get connectionStream {
    _ensureInitialized();
    return _connectionStatusController!.stream;
  }

  /// Current connection status
  bool get isConnected => _isConnected;

  /// Check current connectivity status
  Future<bool> checkConnectivity() async {
    try {
      _lastResult = await _connectivity.checkConnectivity();
      _updateConnectionStatus(_lastResult);
      return _isConnected;
    } catch (e) {
      _logger.e('ConnectivityService: Error checking connectivity', error: e);
      return false;
    }
  }

  /// Get detailed connectivity results
  Future<List<ConnectivityResult>> getConnectivityResults() async {
    try {
      _lastResult = await _connectivity.checkConnectivity();
      return _lastResult;
    } catch (e) {
      _logger.e('ConnectivityService: Error getting connectivity results', error: e);
      return [];
    }
  }

  /// Check if we have specific connection type
  bool hasConnectionType(ConnectivityResult type) {
    return _lastResult.contains(type);
  }

  /// Check if connected via WiFi
  bool get isOnWifi => hasConnectionType(ConnectivityResult.wifi);

  /// Check if connected via mobile data
  bool get isOnMobileData => hasConnectionType(ConnectivityResult.mobile);

  /// Initialize the connectivity listener
  void _ensureInitialized() {
    if (_isInitialized) return;

    _connectionStatusController = StreamController<bool>.broadcast();
    _connectivity.onConnectivityChanged.listen(_handleConnectivityChange);
    _isInitialized = true;

    // Check initial state
    checkConnectivity();
  }

  /// Handle connectivity change events
  void _handleConnectivityChange(List<ConnectivityResult> result) {
    _lastResult = result;
    final wasConnected = _isConnected;
    _updateConnectionStatus(result);

    // Only emit if state actually changed
    if (wasConnected != _isConnected) {
      _logger.i('ConnectivityService: Connection status changed to $_isConnected');
      _connectionStatusController?.add(_isConnected);
    }
  }

  /// Update internal connection status
  void _updateConnectionStatus(List<ConnectivityResult> result) {
    _isConnected = result.isNotEmpty && !result.contains(ConnectivityResult.none);
  }

  /// Dispose resources
  void dispose() {
    _connectionStatusController?.close();
    _connectionStatusController = null;
    _isInitialized = false;
  }
}