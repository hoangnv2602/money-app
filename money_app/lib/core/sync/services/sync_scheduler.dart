import 'dart:async';
import 'package:logger/logger.dart';

/// Configuration for sync scheduling
class SyncScheduleConfig {
  final Duration syncInterval;
  final Duration minSyncInterval;
  final Duration maxIdleTime;
  final bool enableAutoSync;
  final bool syncOnAppResume;
  final bool syncOnConnectivityChange;
  final int maxItemsPerBatch;

  const SyncScheduleConfig({
    this.syncInterval = const Duration(minutes: 5),
    this.minSyncInterval = const Duration(seconds: 30),
    this.maxIdleTime = const Duration(minutes: 30),
    this.enableAutoSync = true,
    this.syncOnAppResume = true,
    this.syncOnConnectivityChange = true,
    this.maxItemsPerBatch = 50,
  });

  /// Default schedule config
  static const defaultConfig = SyncScheduleConfig();

  /// Aggressive schedule for testing
  static const aggressive = SyncScheduleConfig(
    syncInterval: Duration(minutes: 1),
    minSyncInterval: Duration(seconds: 15),
    enableAutoSync: true,
    syncOnAppResume: true,
    syncOnConnectivityChange: true,
  );

  /// Relaxed schedule for low-end devices
  static const relaxed = SyncScheduleConfig(
    syncInterval: Duration(minutes: 15),
    minSyncInterval: const Duration(minutes: 1),
    enableAutoSync: true,
    syncOnAppResume: true,
    syncOnConnectivityChange: true,
    maxItemsPerBatch: 25,
  );
}

/// Handles scheduling of sync operations
class SyncScheduler {
  final Logger _logger;
  final SyncScheduleConfig _config;

  Timer? _periodicSyncTimer;
  DateTime? _lastSyncTime;
  bool _isEnabled = false;

  // Callbacks
  VoidCallback? onScheduleTriggered;
  VoidCallback? onIdleTimeout;

  SyncScheduler({
    Logger? logger,
    SyncScheduleConfig config = const SyncScheduleConfig(),
  })  : _logger = logger ?? Logger(),
        _config = config;

  /// Current schedule config
  SyncScheduleConfig get config => _config;

  /// Whether scheduler is currently enabled
  bool get isEnabled => _isEnabled;

  /// Time since last sync
  DateTime? get lastSyncTime => _lastSyncTime;

  Duration? get timeSinceLastSync {
    if (_lastSyncTime == null) return null;
    return DateTime.now().difference(_lastSyncTime!);
  }

  /// Whether should run sync based on idle time
  bool get shouldRunIdleSync {
    if (_lastSyncTime == null) return true;
    return DateTime.now().difference(_lastSyncTime!) >= _config.maxIdleTime;
  }

  /// Start the scheduler
  void start() {
    if (_isEnabled) return;

    _logger.i('SyncScheduler: Starting with interval ${_config.syncInterval}');
    _isEnabled = true;

    // Start periodic sync timer
    _periodicSyncTimer = Timer.periodic(
      _config.syncInterval,
      (_) => _onTimerTick(),
    );
  }

  /// Stop the scheduler
  void stop() {
    _logger.i('SyncScheduler: Stopping');
    _isEnabled = false;
    _periodicSyncTimer?.cancel();
    _periodicSyncTimer = null;
  }

  /// Notify scheduler that sync completed
  void onSyncCompleted({Duration? duration}) {
    _lastSyncTime = DateTime.now();
    _logger.d('SyncScheduler: Sync completed, last sync updated');
  }

  /// Notify scheduler that app resumed
  void onAppResumed() {
    if (!_config.syncOnAppResume) return;
    _logger.d('SyncScheduler: App resumed, checking if sync needed');
    onScheduleTriggered?.call();
  }

  /// Notify scheduler of connectivity change
  void onConnectivityChanged(bool isConnected) {
    if (!_config.syncOnConnectivityChange) return;
    if (isConnected) {
      _logger.d('SyncScheduler: Connectivity restored, triggering sync');
      onScheduleTriggered?.call();
    }
  }

  /// Manually trigger a sync
  void triggerSync() {
    _logger.d('SyncScheduler: Manual sync triggered');
    onScheduleTriggered?.call();
  }

  /// Reset the scheduler (clear timers, etc)
  void reset() {
    stop();
    _lastSyncTime = null;
  }

  void _onTimerTick() {
    if (!_isEnabled) return;

    _logger.d('SyncScheduler: Periodic tick, checking if sync needed');

    // Check if enough time has passed since last sync
    if (timeSinceLastSync != null && timeSinceLastSync! < _config.minSyncInterval) {
      _logger.d('SyncScheduler: Too soon since last sync, skipping');
      return;
    }

    // Trigger sync
    onScheduleTriggered?.call();
  }

  /// Dispose resources
  void dispose() {
    stop();
    onScheduleTriggered = null;
    onIdleTimeout = null;
  }
}

/// Type alias for void callback
typedef VoidCallback = void Function();