import 'dart:async';
import '../dao/sync_dao.dart';
import '../models/sync_models.dart';
import '../services/connectivity_service.dart';
import '../services/sync_logger.dart';
import '../services/retry_handler.dart';
import '../sync_executor.dart';
import 'sync_service.dart';

/// High-level manager for coordinating sync operations across the app
/// This is the main class that other parts of the app should interact with
class SyncManager {
  final SyncService _syncService;
  final SyncLogger _logger;

  // Configuration
  bool _autoSyncEnabled = true;
  bool _syncOnWifiOnly = false;

  // Stream controllers
  final StreamController<SyncStatus> _statusController = StreamController.broadcast();
  final StreamController<String> _notificationController = StreamController.broadcast();

  SyncManager({
    required SyncService syncService,
    SyncLogger? logger,
  })  : _syncService = syncService,
        _logger = logger ?? SyncLogger(prefix: 'SyncManager');

  /// Stream of sync status changes
  Stream<SyncStatus> get statusStream => _statusController.stream;

  /// Stream of sync notifications (for UI to show messages)
  Stream<String> get notifications => _notificationController.stream;

  /// Whether auto sync is enabled
  bool get autoSyncEnabled => _autoSyncEnabled;

  /// Whether currently syncing
  bool get isSyncing => _syncService.isSyncing;

  /// Current sync configuration
  SyncConfig get config => _syncService.config;

  /// Initialize sync manager
  Future<void> initialize() async {
    _logger.logInfo('SyncManager: Initializing...');

    // Listen to sync events
    _syncService.events.listen(_handleSyncEvent);

    // Initialize the underlying service
    await _syncService.initialize();

    _logger.logInfo('SyncManager: Initialized');
  }

  /// Enable or disable auto sync
  void setAutoSync(bool enabled) {
    _logger.logInfo('SyncManager: Setting auto sync to $enabled');
    _autoSyncEnabled = enabled;
    _syncService.updateConfig(config.copyWith(autoSyncEnabled: enabled));
  }

  /// Enable sync only on WiFi
  void setSyncOnWifiOnly(bool wifiOnly) {
    _logger.logInfo('SyncManager: Setting sync on WiFi only to $wifiOnly');
    _syncOnWifiOnly = wifiOnly;
  }

  /// Queue a transaction for sync
  Future<void> queueTransaction({
    required String transactionId,
    required Map<String, dynamic> data,
    SyncActionType action = SyncActionType.create,
    int priority = 0,
  }) async {
    await _queueEntity(
      entityType: 'transactions',
      entityId: transactionId,
      actionType: action,
      payload: data,
      priority: priority,
    );
  }

  /// Queue a wallet for sync
  Future<void> queueWallet({
    required String walletId,
    required Map<String, dynamic> data,
    SyncActionType action = SyncActionType.create,
    int priority = 0,
  }) async {
    await _queueEntity(
      entityType: 'wallets',
      entityId: walletId,
      actionType: action,
      payload: data,
      priority: priority,
    );
  }

  /// Queue a category for sync
  Future<void> queueCategory({
    required String categoryId,
    required Map<String, dynamic> data,
    SyncActionType action = SyncActionType.create,
    int priority = 0,
  }) async {
    await _queueEntity(
      entityType: 'categories',
      entityId: categoryId,
      actionType: action,
      payload: data,
      priority: priority,
    );
  }

  /// Queue a budget for sync
  Future<void> queueBudget({
    required String budgetId,
    required Map<String, dynamic> data,
    SyncActionType action = SyncActionType.create,
    int priority = 0,
  }) async {
    await _queueEntity(
      entityType: 'budgets',
      entityId: budgetId,
      actionType: action,
      payload: data,
      priority: priority,
    );
  }

  /// Queue any entity for sync
  Future<void> _queueEntity({
    required String entityType,
    required String entityId,
    required SyncActionType actionType,
    required Map<String, dynamic> payload,
    int priority = 0,
  }) async {
    _logger.logDebug('SyncManager: Queueing $entityType/$entityId for ${actionType.name}');

    await _syncService.queueForSync(
      entityType: entityType,
      entityId: entityId,
      actionType: actionType,
      payload: payload,
      priority: priority,
    );
  }

  /// Force sync now (manual trigger)
  Future<void> syncNow({List<String>? entityTypes}) async {
    _logger.logInfo('SyncManager: Manual sync triggered for ${entityTypes?.join(", ") ?? "all"}');
    _statusController.add(SyncStatus.syncing);

    try {
      final result = await _syncService.syncNow(entityTypes: entityTypes, force: true);
      _statusController.add(result.isSuccess ? SyncStatus.completed : SyncStatus.failed);
    } catch (e) {
      _logger.logError('SyncManager: Sync failed', e);
      _statusController.add(SyncStatus.failed);
    }
  }

  /// Get current sync statistics
  Future<SyncStatistics> getStatistics() async {
    return _syncService.getStatistics();
  }

  /// Notify app resumed (call from app lifecycle observer)
  void onAppResumed() {
    _logger.logDebug('SyncManager: App resumed');
    _syncService.onAppResumed();
  }

  /// Handle sync events and emit appropriate notifications
  void _handleSyncEvent(SyncEvent event) {
    if (event.syncStarted == true) {
      _statusController.add(SyncStatus.syncing);
    } else if (event.syncCompleted == true) {
      _statusController.add(SyncStatus.completed);
      if (event.itemsFailed != null && event.itemsFailed! > 0) {
        _notificationController.add('Sync completed with ${event.itemsFailed} failures');
      }
    } else if (event.syncFailed == true) {
      _statusController.add(SyncStatus.failed);
      _notificationController.add('Sync failed: ${event.errorMessage}');
    } else if (event.queueUpdated != null) {
      // Could show "Changes saved, will sync soon"
    }
  }

  /// Dispose resources
  void dispose() {
    _logger.logInfo('SyncManager: Disposing');
    _statusController.close();
    _notificationController.close();
  }
}

/// Sync status enum
enum SyncStatus {
  idle,
  syncing,
  completed,
  failed,
  offline,
}

extension SyncStatusExtension on SyncStatus {
  String get displayName {
    switch (this) {
      case SyncStatus.idle:
        return 'Idle';
      case SyncStatus.syncing:
        return 'Syncing...';
      case SyncStatus.completed:
        return 'Synced';
      case SyncStatus.failed:
        return 'Sync failed';
      case SyncStatus.offline:
        return 'Offline';
    }
  }

  bool get isActive => this == SyncStatus.syncing;
}