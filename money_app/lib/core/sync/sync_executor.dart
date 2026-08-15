import 'dart:async';
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

import '../../constants/api_endpoints.dart';
import '../dao/sync_dao.dart';
import '../models/sync_models.dart';
import '../services/sync_logger.dart';

/// Configuration for sync executor
class SyncExecutorConfig {
  final int batchSize;
  final Duration requestTimeout;
  final bool continueOnError;
  final bool validatePayloads;

  const SyncExecutorConfig({
    this.batchSize = 50,
    this.requestTimeout = const Duration(seconds: 30),
    this.continueOnError = true,
    this.validatePayloads = true,
  });

  static const defaultConfig = SyncExecutorConfig();
}

/// Executes sync operations against remote API using structured endpoints
class SyncExecutor {
  final Dio _dio;
  final SyncDao _syncDao;
  final SyncLogger _logger;
  final SyncExecutorConfig _config;

  bool _isExecuting = false;

  SyncExecutor({
    required Dio dio,
    required SyncDao syncDao,
    SyncLogger? logger,
    SyncExecutorConfig config = const SyncExecutorConfig(),
  })  : _dio = dio,
        _syncDao = syncDao,
        _logger = logger ?? SyncLogger(),
        _config = config;

  bool get isExecuting => _isExecuting;

  /// Execute a single sync operation
  Future<SyncResult> executeOperation(SyncOperation operation) async {
    _logger.logSyncStart(operation);

    try {
      await _syncDao.markAsSyncing(operation.queueId);
      final response = await _executeApiCall(operation);
      await _syncDao.markAsSynced(operation.queueId, lastSyncedAt: DateTime.now());

      await _syncDao.recordSyncHistory(
        entityType: operation.entityType,
        entityId: operation.entityId,
        actionType: operation.action.name,
        syncStatus: 'success',
        durationMs: null,
      );

      final result = SyncResult.success(
        queueId: operation.queueId,
        serverId: response.data['id']?.toString(),
        serverTimestamp: DateTime.tryParse(response.data['updated_at'] ?? ''),
        serverData: response.data['data'] as Map<String, dynamic>?,
      );

      _logger.logSyncComplete(operation, result);
      return result;
    } catch (e) {
      final errorMessage = e.toString();

      await _syncDao.markAsFailed(operation.queueId, errorMessage);
      await _syncDao.incrementRetryCount(operation.queueId);

      await _syncDao.recordSyncHistory(
        entityType: operation.entityType,
        entityId: operation.entityId,
        actionType: operation.action.name,
        syncStatus: 'failed',
        errorMessage: errorMessage,
      );

      final result = SyncResult.failure(queueId: operation.queueId, errorMessage: errorMessage);
      _logger.logSyncComplete(operation, result);
      return result;
    }
  }

  /// Execute batch of operations
  Future<BatchSyncResult> executeBatch(List<SyncOperation> operations) async {
    if (_isExecuting) {
      _logger.logWarning('SyncExecutor: Already executing, skipping batch');
      return BatchSyncResult(
        totalItems: operations.length,
        successCount: 0,
        failureCount: 0,
        results: [],
        duration: Duration.zero,
      );
    }

    _isExecuting = true;
    final stopwatch = Stopwatch()..start();
    _logger.logBatchSyncStart(operations);

    final results = <SyncResult>[];
    int successCount = 0;
    int failureCount = 0;

    for (int i = 0; i < operations.length; i += _config.batchSize) {
      final batch = operations.skip(i).take(_config.batchSize).toList();

      for (final operation in batch) {
        final result = await executeOperation(operation);
        results.add(result);

        if (result.isSuccess) {
          successCount++;
        } else {
          failureCount++;
          if (!_config.continueOnError) break;
        }
      }
    }

    stopwatch.stop();
    _isExecuting = false;

    final batchResult = BatchSyncResult(
      totalItems: operations.length,
      successCount: successCount,
      failureCount: failureCount,
      results: results,
      duration: stopwatch.elapsed,
    );

    _logger.logBatchSyncComplete(batchResult);
    return batchResult;
  }

  /// Execute API call for a sync operation
  Future<Response> _executeApiCall(SyncOperation operation) async {
    final endpoint = _getEndpoint(operation);
    final method = _getHttpMethod(operation.action);
    final payload = operation.toApiPayload();

    final options = Options(
      sendTimeout: _config.requestTimeout,
      receiveTimeout: _config.requestTimeout,
    );

    if (operation.idempotencyKey != null) {
      options.headers = {
        'X-Idempotency-Key': operation.idempotencyKey,
      };
    }

    try {
      switch (method) {
        case 'POST':
          return await _dio.post(endpoint, data: payload, options: options);
        case 'PUT':
          return await _dio.put(endpoint, data: payload, options: options);
        case 'DELETE':
          return await _dio.delete(endpoint, data: payload, options: options);
        case 'PATCH':
          return await _dio.patch(endpoint, data: payload, options: options);
        default:
          throw Exception('Unsupported HTTP method: $method');
      }
    } on DioException catch (e) {
      _logger.logError('SyncExecutor: API call failed', e, e.stackTrace);
      rethrow;
    }
  }

  /// Get API endpoint for sync operation using SyncEndpoints
  String _getEndpoint(SyncOperation operation) {
    switch (operation.entityType) {
      case 'transactions':
        return operation.action == SyncOperationAction.create
            ? TransactionEndpoints.create
            : TransactionEndpoints.update(operation.entityId);
      case 'wallets':
        return operation.action == SyncOperationAction.create
            ? WalletEndpoints.create
            : WalletEndpoints.update(operation.entityId);
      case 'categories':
        return CategoryEndpoints.list;
      case 'budgets':
        return operation.action == SyncOperationAction.create
            ? BudgetEndpoints.create
            : BudgetEndpoints.update(operation.entityId);
      case 'books':
        return operation.action == SyncOperationAction.create
            ? BookEndpoints.create
            : BookEndpoints.update(operation.entityId);
      case 'subscriptions':
        return operation.action == SyncOperationAction.create
            ? SubscriptionEndpoints.create
            : SubscriptionEndpoints.update(operation.entityId);
      case 'recurring':
        return operation.action == SyncOperationAction.create
            ? RecurringEndpoints.create
            : RecurringEndpoints.update(operation.entityId);
      default:
        // Fallback to generic sync endpoint
        return SyncEndpoints.entitySync(operation.entityType);
    }
  }

  /// Map sync action to HTTP method
  String _getHttpMethod(SyncOperationAction action) {
    switch (action) {
      case SyncOperationAction.create:
        return 'POST';
      case SyncOperationAction.update:
        return 'PUT';
      case SyncOperationAction.delete:
        return 'DELETE';
    }
  }
}