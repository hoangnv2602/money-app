import 'package:logger/logger.dart';
import '../models/sync_models.dart';

/// Log levels for sync operations
enum SyncLogLevel { debug, info, warning, error }

/// Structured logger for sync operations
class SyncLogger {
  final Logger _logger;
  final String _prefix;

  SyncLogger({
    Logger? logger,
    String prefix = 'Sync',
  })  : _logger = logger ?? Logger(),
        _prefix = prefix;

  /// Log a sync operation start
  void logSyncStart(SyncOperation operation) {
    _log(
      SyncLogLevel.info,
      '━━━ SYNC START ━━━',
      'Entity: ${operation.entityType}/${operation.entityId}, '
          'Action: ${operation.action.name}, '
          'Queue ID: ${operation.queueId}, '
          'Retry: ${operation.retryCount}',
    );
  }

  /// Log a sync operation completion
  void logSyncComplete(SyncOperation operation, SyncResult result) {
    if (result.isSuccess) {
      _log(
        SyncLogLevel.info,
        '━━━ SYNC SUCCESS ━━━',
        'Entity: ${operation.entityType}/${operation.entityId}, '
            'Queue ID: ${operation.queueId}'
            '${result.serverId != null ? ', Server ID: ${result.serverId}' : ''}',
      );
    } else {
      _log(
        SyncLogLevel.warning,
        '━━━ SYNC FAILED ━━━',
        'Entity: ${operation.entityType}/${operation.entityId}, '
            'Queue ID: ${operation.queueId}, '
            'Error: ${result.errorMessage}',
      );
    }
  }

  /// Log batch sync start
  void logBatchSyncStart(List<SyncOperation> operations) {
    _log(
      SyncLogLevel.info,
      '━━━ BATCH SYNC START ━━━',
      'Total operations: ${operations.length}, '
          'Entities: ${operations.map((o) => o.entityType).toSet().join(", ")}',
    );
  }

  /// Log batch sync completion
  void logBatchSyncComplete(BatchSyncResult result) {
    final status = result.allSuccessful
        ? 'SUCCESS'
        : result.hasFailures
            ? 'PARTIAL'
            : 'FAILED';

    _log(
      SyncLogLevel.info,
      '━━━ BATCH SYNC $status ━━━',
      'Total: ${result.totalItems}, '
          'Success: ${result.successCount}, '
          'Failed: ${result.failureCount}, '
          'Duration: ${result.duration.inMilliseconds}ms',
    );
  }

  /// Log connectivity change
  void logConnectivityChange(bool isConnected, String? connectionType) {
    _log(
      SyncLogLevel.info,
      '━━━ CONNECTIVITY ━━━',
      'Connected: $isConnected${connectionType != null ? ', Type: $connectionType' : ''}',
    );
  }

  /// Log retry attempt
  void logRetryAttempt(
    SyncOperation operation,
    int attemptNumber,
    Duration delay,
  ) {
    _log(
      SyncLogLevel.warning,
      '━━━ RETRY ━━━',
      'Entity: ${operation.entityType}/${operation.entityId}, '
          'Attempt: $attemptNumber, '
          'Delay: ${delay.inMilliseconds}ms',
    );
  }

  /// Log conflict resolution
  void logConflictResolution(ConflictResolution conflict) {
    _log(
      SyncLogLevel.info,
      '━━━ CONFLICT RESOLVED ━━━',
      'Entity: ${conflict.entityType}/${conflict.entityId}, '
          'Strategy: ${conflict.strategy.name}',
    );
  }

  /// Log queue statistics
  void logQueueStatistics(SyncStatistics stats) {
    _log(
      SyncLogLevel.info,
      '━━━ QUEUE STATS ━━━',
      'Pending: ${stats.pendingCount}, '
          'Syncing: ${stats.syncingCount}, '
          'Failed: ${stats.failedCount}, '
          'Synced today: ${stats.totalSyncedToday}'
          '${stats.lastSyncAt != null ? ', Last sync: ${stats.lastSyncAt}' : ''}',
    );
  }

  /// Log error with stack trace
  void logError(String message, Object? error, [StackTrace? stackTrace]) {
    _logger.e('$_prefix: $message', error: error, stackTrace: stackTrace);
  }

  /// Log warning
  void logWarning(String message) {
    _logger.w('$_prefix: $message');
  }

  /// Log debug message
  void logDebug(String message) {
    _logger.d('$_prefix: $message');
  }

  /// Log info message
  void logInfo(String message) {
    _logger.i('$_prefix: $message');
  }

  /// Internal log method
  void _log(SyncLogLevel level, String title, String message) {
    final formatted = '$title\n  $message';
    switch (level) {
      case SyncLogLevel.debug:
        _logger.d(formatted);
        break;
      case SyncLogLevel.info:
        _logger.i(formatted);
        break;
      case SyncLogLevel.warning:
        _logger.w(formatted);
        break;
      case SyncLogLevel.error:
        _logger.e(formatted);
        break;
    }
  }

  /// Create a child logger with additional prefix
  SyncLogger child(String additionalPrefix) {
    return SyncLogger(
      logger: _logger,
      prefix: '$_prefix/$additionalPrefix',
    );
  }
}

/// Global sync logger instance
final syncLogger = SyncLogger();