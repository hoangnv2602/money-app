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
  List<ConnectivityResult> _lastResult = [];

  ConnectivityService({
    Connectivity? connectivity,
    required Logger logger,
  })  : _connectivity = connectivity ?? Connectivity(),
        _logger = logger;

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
      _logger.e('ConnectivityService: Error checking connectivity', e);
      return false;
    }
  }

  /// Check if connected via WiFi
  bool get isOnWifi => _lastResult.contains(ConnectivityResult.wifi);

  /// Check if connected via mobile data
  bool get isOnMobileData => _lastResult.contains(ConnectivityResult.mobile);

  void _ensureInitialized() {
    if (_isInitialized) return;

    _connectionStatusController = StreamController<bool>.broadcast();
    _connectivity.onConnectivityChanged.listen(_handleConnectivityChange);
    _isInitialized = true;

    checkConnectivity();
  }

  void _handleConnectivityChange(List<ConnectivityResult> result) {
    _lastResult = result;
    final wasConnected = _isConnected;
    _updateConnectionStatus(result);

    if (wasConnected != _isConnected) {
      _logger.i('ConnectivityService: Connection changed to $_isConnected');
      _connectionStatusController?.add(_isConnected);
    }
  }

  void _updateConnectionStatus(List<ConnectivityResult> result) {
    _isConnected = result.isNotEmpty && !result.contains(ConnectivityResult.none);
  }

  void dispose() {
    _connectionStatusController?.close();
    _connectionStatusController = null;
    _isInitialized = false;
  }
}