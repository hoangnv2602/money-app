
import '../dao/sync_dao.dart';

/// Base class for all syncable entities
abstract class SyncableEntity {
  String get id;
  String get entityType;
  DateTime get updatedAt;
  Map<String, dynamic> toJson();
}

/// Represents a sync operation to be executed
class SyncOperation {
  final int queueId;
  final String entityType;
  final String entityId;
  final SyncOperationAction action;
  final Map<String, dynamic> payload;
  final String? idempotencyKey;
  final int retryCount;

  SyncOperation({
    required this.queueId,
    required this.entityType,
    required this.entityId,
    required this.action,
    required this.payload,
    this.idempotencyKey,
    this.retryCount = 0,
  });

  factory SyncOperation.fromQueueEntry(SyncQueueEntry entry) {
    return SyncOperation(
      queueId: entry.id,
      entityType: entry.entityType,
      entityId: entry.entityId,
      action: SyncOperationAction.values.firstWhere(
        (e) => e.name == entry.actionType.name,
        orElse: () => SyncOperationAction.create,
      ),
      payload: entry.payloadAsMap,
      idempotencyKey: entry.idempotencyKey,
      retryCount: entry.retryCount,
    );
  }

  Map<String, dynamic> toApiPayload() {
    return {
      'entity_type': entityType,
      'entity_id': entityId,
      'action': action.name,
      'payload': payload,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      'timestamp': DateTime.now().toIso8601String(),
    };
  }

  SyncOperation copyWith({
    int? queueId,
    String? entityType,
    String? entityId,
    SyncOperationAction? action,
    Map<String, dynamic>? payload,
    String? idempotencyKey,
    int? retryCount,
  }) {
    return SyncOperation(
      queueId: queueId ?? this.queueId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      action: action ?? this.action,
      payload: payload ?? this.payload,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      retryCount: retryCount ?? this.retryCount,
    );
  }
}

enum SyncOperationAction { create, update, delete }

/// Result of a sync operation
class SyncResult {
  final int queueId;
  final bool success;
  final String? errorMessage;
  final String? serverId; // ID returned from server for creates
  final DateTime? serverTimestamp;
  final Map<String, dynamic>? serverData; // Updated data from server

  const SyncResult({
    required this.queueId,
    required this.success,
    this.errorMessage,
    this.serverId,
    this.serverTimestamp,
    this.serverData,
  });

  factory SyncResult.success({
    required int queueId,
    String? serverId,
    DateTime? serverTimestamp,
    Map<String, dynamic>? serverData,
  }) {
    return SyncResult(
      queueId: queueId,
      success: true,
      serverId: serverId,
      serverTimestamp: serverTimestamp,
      serverData: serverData,
    );
  }

  factory SyncResult.failure({required int queueId, required String errorMessage}) {
    return SyncResult(
      queueId: queueId,
      success: false,
      errorMessage: errorMessage,
    );
  }

  bool get isSuccess => success;
  bool get isFailure => !success;
}

/// Batch sync result
class BatchSyncResult {
  final int totalItems;
  final int successCount;
  final int failureCount;
  final List<SyncResult> results;
  final Duration duration;
  final DateTime completedAt;

  BatchSyncResult({
    required this.totalItems,
    required this.successCount,
    required this.failureCount,
    required this.results,
    required this.duration,
  }) : completedAt = DateTime.now();

  double get successRate => totalItems > 0 ? successCount / totalItems : 0;
  bool get allSuccessful => failureCount == 0;
  bool get hasFailures => failureCount > 0;

  List<SyncResult> get successes => results.where((r) => r.isSuccess).toList();
  List<SyncResult> get failures => results.where((r) => r.isFailure).toList();
}

/// Sync statistics for monitoring
class SyncStatistics {
  final int pendingCount;
  final int syncingCount;
  final int failedCount;
  final int totalSyncedToday;
  final Duration? lastSyncDuration;
  final DateTime? lastSyncAt;
  final List<EntitySyncSummary> entitySummaries;

  SyncStatistics({
    required this.pendingCount,
    required this.syncingCount,
    required this.failedCount,
    required this.totalSyncedToday,
    this.lastSyncDuration,
    this.lastSyncAt,
    required this.entitySummaries,
  });

  bool get hasPendingItems => pendingCount > 0;
  bool get hasFailedItems => failedCount > 0;
  bool get isSyncing => syncingCount > 0;
}

/// Summary of sync activity per entity type
class EntitySyncSummary {
  final String entityType;
  final int pendingCount;
  final int failedCount;
  final int totalSynced;
  final DateTime? lastSyncedAt;

  EntitySyncSummary({
    required this.entityType,
    required this.pendingCount,
    required this.failedCount,
    required this.totalSynced,
    this.lastSyncedAt,
  });
}

/// Conflict resolution result
class ConflictResolution {
  final String entityType;
  final String entityId;
  final ConflictStrategy strategy;
  final Map<String, dynamic> localData;
  final Map<String, dynamic> serverData;
  final Map<String, dynamic> resolvedData;
  final DateTime resolvedAt;

  ConflictResolution({
    required this.entityType,
    required this.entityId,
    required this.strategy,
    required this.localData,
    required this.serverData,
    required this.resolvedData,
  }) : resolvedAt = DateTime.now();
}

enum ConflictStrategy { lastWriteWins, serverWins, localWins, manual }