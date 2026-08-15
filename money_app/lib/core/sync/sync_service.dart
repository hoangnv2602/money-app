import 'dart:async';
import 'dao/sync_dao.dart';
import 'models/sync_models.dart';
import 'services/connectivity_service.dart';
import 'services/retry_handler.dart';
import 'services/sync_scheduler.dart';
import 'services/sync_logger.dart';
import 'sync_executor.dart';

/// Configuration for the sync service
class SyncConfig {
  final bool autoSyncEnabled;
  final bool syncOnConnectivityChange;
  final bool syncOnAppResume;
  final Duration syncInterval;
  final int maxRetries;
  final RetryConfig retryConfig;

  const SyncConfig({
    this.autoSyncEnabled = true,
    this.syncOnConnectivityChange = true,
    this.syncOnAppResume = true,
    this.syncInterval = const Duration(minutes: 5),
    this.maxRetries = 5,
    this.retryConfig = RetryConfig.sync,
  });

  static const defaultConfig = SyncConfig();

  SyncConfig copyWith({
    bool? autoSyncEnabled,
    bool? syncOnConnectivityChange,
    bool? syncOnAppResume,
    Duration? syncInterval,
    int? maxRetries,
    RetryConfig? retryConfig,
  }) {
    return SyncConfig(
      autoSyncEnabled: autoSyncEnabled ?? this.autoSyncEnabled,
      syncOnConnectivityChange:
          syncOnConnectivityChange ?? this.syncOnConnectivityChange,
      syncOnAppResume: syncOnAppResume ?? this.syncOnAppResume,
      syncInterval: syncInterval ?? this.syncInterval,
      maxRetries: maxRetries ?? this.maxRetries,
      retryConfig: retryConfig ?? this.retryConfig,
    );
  }
}

/// Main sync service that orchestrates all sync operations
/// This is the primary entry point for triggering syncs
class SyncService {
  final SyncDao _syncDao;
  final ConnectivityService _connectivityService;
  final SyncExecutor _executor;
  final SyncScheduler _scheduler;
  final RetryHandler _retryHandler;
  final SyncLogger _logger;

  SyncConfig _config;
  bool _isInitialized = false;
  bool _isSyncing = false;

  // Stream controllers
  final StreamController<SyncEvent> _eventController = StreamController.broadcast();
  final StreamController<SyncStatistics> _statisticsController = StreamController.broadcast();

  // Subscriptions
  StreamSubscription<bool>? _connectivitySubscription;

  SyncService({
    required SyncDao syncDao,
    required ConnectivityService connectivityService,
    required SyncExecutor executor,
    required SyncScheduler scheduler,
    RetryHandler? retryHandler,
    SyncLogger? logger,
    SyncConfig config = const SyncConfig(),
  })  : _syncDao = syncDao,
        _connectivityService = connectivityService,
        _executor = executor,
        _scheduler = scheduler,
        _retryHandler = retryHandler ?? RetryHandler(config: config.retryConfig),
        _logger = logger ?? SyncLogger(),
        _config = config;

  /// Stream of sync events
  Stream<SyncEvent> get events => _eventController.stream;

  /// Stream of sync statistics
  Stream<SyncStatistics> get statistics => _statisticsController.stream;

  /// Whether sync is currently in progress
  bool get isSyncing => _isSyncing;

  /// Whether service is initialized
  bool get isInitialized => _isInitialized;

  /// Current configuration
  SyncConfig get config => _config;

  /// Initialize the sync service
  Future<void> initialize() async {
    if (_isInitialized) return;

    _logger.logInfo('SyncService: Initializing...');

    // Set up connectivity listener
    _connectivitySubscription = _connectivityService.connectionStream.listen(_onConnectivityChanged);

    // Set up scheduler callbacks
    _scheduler.onScheduleTriggered = _onScheduleTriggered;
    _scheduler.onIdleTimeout = _onIdleTimeout;

    // Start scheduler if enabled
    if (_config.autoSyncEnabled) {
      _scheduler.start();
    }

    _isInitialized = true;
    _logger.logInfo('SyncService: Initialized successfully');
  }

  /// Update sync configuration
  void updateConfig(SyncConfig newConfig) {
    _logger.logInfo('SyncService: Updating config');
    _config = newConfig;

    // Update scheduler
    if (newConfig.autoSyncEnabled) {
      _scheduler.start();
    } else {
      _scheduler.stop();
    }
  }

  /// Queue an entity for sync
  Future<void> queueForSync({
    required String entityType,
    required String entityId,
    required SyncActionType actionType,
    required Map<String, dynamic> payload,
    int priority = 0,
  }) async {
    _logger.logDebug('SyncService: Queueing ${actionType.name} for $entityType/$entityId');

    await _syncDao.queueForSync(
      entityType: entityType,
      entityId: entityId,
      actionType: actionType,
      payload: payload,
      priority: priority,
    );

    // Emit event
    _emitEvent(SyncEvent.queueUpdated(entityType: entityType, entityId: entityId));

    // Trigger sync if online
    if (_connectivityService.isConnected) {
      _triggerSyncIfNeeded();
    }
  }

  /// Trigger a sync operation
  Future<SyncResult> syncNow({
    List<String>? entityTypes,
    bool force = false,
  }) async {
    if (_isSyncing && !force) {
      _logger.logWarning('SyncService: Sync already in progress');
      return SyncResult.failure(queueId: 0, errorMessage: 'Sync already in progress');
    }

    _logger.logInfo('SyncService: Starting sync${entityTypes != null ? ' for ${entityTypes.join(", ")}' : ''}');

    _isSyncing = true;
    _emitEvent(const SyncEvent(syncStarted: true));

    try {
      // Get pending items
      final pendingItems = await _syncDao.getPendingItems(limit: 50);

      // Filter by entity types if specified
      final filteredItems = entityTypes != null
          ? pendingItems.where((item) => entityTypes.contains(item.entityType)).toList()
          : pendingItems;

      if (filteredItems.isEmpty) {
        _logger.logInfo('SyncService: No pending items to sync');
        _emitEvent(const SyncEvent(syncCompleted: true, itemsSynced: 0));
        return SyncResult.success(queueId: 0);
      }

      // Convert to operations
      final operations = filteredItems.map((e) => SyncOperation.fromQueueEntry(e)).toList();

      // Execute batch with retry
      final result = await _retryHandler.executeWithRetry(
        () => _executor.executeBatch(operations),
        operationName: 'batch_sync',
      );

      // Emit completion event
      _emitEvent(SyncEvent(
        syncCompleted: true,
        itemsSynced: result.successCount,
        itemsFailed: result.failureCount,
        duration: result.duration.inMilliseconds,
      ));

      // Update statistics
      await _updateStatistics();

      return result.successes.isNotEmpty ? result.successes.first : result.failures.first;
    } catch (e) {
      _logger.logError('SyncService: Sync failed', e);
      _emitEvent(SyncEvent(syncFailed: true, errorMessage: e.toString()));
      return SyncResult.failure(queueId: 0, errorMessage: e.toString());
    } finally {
      _isSyncing = false;
      _scheduler.onSyncCompleted();
    }
  }

  /// Get current sync statistics
  Future<SyncStatistics> getStatistics() async {
    final pendingCount = await _syncDao.getPendingCount();
    final entityTypes = await _syncDao.getQueuedEntityTypes();

    final summaries = <EntitySyncSummary>[];
    for (final type in entityTypes) {
      final metadata = await _syncDao.getSyncMetadata(type);
      summaries.add(EntitySyncSummary(
        entityType: type,
        pendingCount: 0, // Will be calculated from queue
        failedCount: 0,
        totalSynced: metadata?.itemsSynced ?? 0,
        lastSyncedAt: metadata?.lastSyncedAt,
      ));
    }

    return SyncStatistics(
      pendingCount: pendingCount,
      syncingCount: _isSyncing ? 1 : 0,
      failedCount: 0,
      totalSyncedToday: summaries.fold(0, (sum, s) => sum + s.totalSynced),
      lastSyncAt: _scheduler.lastSyncTime,
      entitySummaries: summaries,
    );
  }

  /// Check if should trigger sync based on connectivity
  void _triggerSyncIfNeeded() {
    if (!_connectivityService.isConnected) return;
    if (_isSyncing) return;

    _scheduler.triggerSync();
  }

  /// Handle connectivity change
  void _onConnectivityChanged(bool isConnected) {
    _logger.logConnectivityChange(isConnected, null);

    if (isConnected && _config.syncOnConnectivityChange) {
      _triggerSyncIfNeeded();
    }
  }

  /// Handle scheduled sync trigger
  void _onScheduleTriggered() {
    _logger.logDebug('SyncService: Schedule triggered sync');
    syncNow();
  }

  /// Handle idle timeout
  void _onIdleTimeout() {
    _logger.logDebug('SyncService: Idle timeout sync');
    syncNow();
  }

  /// Handle app resume
  void onAppResumed() {
    if (!_config.syncOnAppResume) return;
    _logger.logDebug('SyncService: App resumed');
    _scheduler.onAppResumed();
  }

  /// Update statistics stream
  Future<void> _updateStatistics() async {
    final stats = await getStatistics();
    _statisticsController.add(stats);
  }

  /// Emit sync event
  void _emitEvent(SyncEvent event) {
    _eventController.add(event);
  }

  /// Dispose resources
  void dispose() {
    _logger.logInfo('SyncService: Disposing');
    _connectivitySubscription?.cancel();
    _scheduler.dispose();
    _eventController.close();
    _statisticsController.close();
  }
}

/// Events emitted by the sync service
class SyncEvent {
  final bool? syncStarted;
  final bool? syncCompleted;
  final bool? syncFailed;
  final int? itemsSynced;
  final int? itemsFailed;
  final int? duration;
  final String? errorMessage;
  final String? entityType;
  final String? entityId;
  final String? queueUpdated;

  const SyncEvent({
    this.syncStarted,
    this.syncCompleted,
    this.syncFailed,
    this.itemsSynced,
    this.itemsFailed,
    this.duration,
    this.errorMessage,
    this.entityType,
    this.entityId,
    this.queueUpdated,
  });

  factory SyncEvent.syncStarted() => const SyncEvent(syncStarted: true);
  factory SyncEvent.syncCompleted({int itemsSynced = 0, int itemsFailed = 0, int? duration}) =>
      SyncEvent(syncCompleted: true, itemsSynced: itemsSynced, itemsFailed: itemsFailed, duration: duration);
  factory SyncEvent.syncFailed(String errorMessage) => SyncEvent(syncFailed: true, errorMessage: errorMessage);
  factory SyncEvent.queueUpdated({required String entityType, required String entityId}) =>
      SyncEvent(queueUpdated: 'updated', entityType: entityType, entityId: entityId);
}