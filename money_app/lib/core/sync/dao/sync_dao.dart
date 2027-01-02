import 'dart:convert';
import 'package:drift/drift.dart';
import '../../database/app_database.dart';
import '../../database/tables/sync_tables.dart';

part 'sync_dao.g.dart';

/// Status of a sync queue item
enum SyncStatus { pending, syncing, synced, failed, deleted }

/// Action type for sync operations
enum SyncActionType { create, update, delete }

/// Data class for sync queue entries
class SyncQueueEntry {
  final int id;
  final String entityType;
  final String entityId;
  final SyncActionType actionType;
  final String payload;
  final SyncStatus status;
  final int retryCount;
  final int priority;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastSyncedAt;
  final String? errorMessage;
  final String? idempotencyKey;

  SyncQueueEntry({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.actionType,
    required this.payload,
    required this.status,
    required this.retryCount,
    required this.priority,
    required this.createdAt,
    required this.updatedAt,
    this.lastSyncedAt,
    this.errorMessage,
    this.idempotencyKey,
  });

  bool get canRetry => status == SyncStatus.failed && retryCount < 5;
  bool get isPending => status == SyncStatus.pending;
  bool get isSyncing => status == SyncStatus.syncing;
  bool get isSynced => status == SyncStatus.synced;
  bool get isFailed => status == SyncStatus.failed;

  Map<String, dynamic> get payloadAsMap => jsonDecode(payload);
  SyncQueueEntry copyWith({
    int? id,
    String? entityType,
    String? entityId,
    SyncActionType? actionType,
    String? payload,
    SyncStatus? status,
    int? retryCount,
    int? priority,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastSyncedAt,
    String? errorMessage,
    String? idempotencyKey,
  }) {
    return SyncQueueEntry(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      actionType: actionType ?? this.actionType,
      payload: payload ?? this.payload,
      status: status ?? this.status,
      retryCount: retryCount ?? this.retryCount,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      errorMessage: errorMessage ?? this.errorMessage,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    );
  }
}

/// Data Access Object for sync queue operations
@DriftAccessor(tables: [SyncQueue, SyncHistory, SyncMetadata])
class SyncDao extends DatabaseAccessor<AppDatabase> with _$SyncDaoMixin {
  SyncDao(super.db);

  // ============ SYNC QUEUE OPERATIONS ============

  /// Insert a new sync queue item
  Future<int> insertSyncQueue(SyncQueueCompanion entry) {
    return into(syncQueue).insert(entry);
  }

  /// Queue an entity for sync with automatic idempotency key generation
  Future<int> queueForSync({
    required String entityType,
    required String entityId,
    required SyncActionType actionType,
    required Map<String, dynamic> payload,
    int priority = 0,
    String? idempotencyKey,
  }) async {
    // Check if already exists with same entity + action
    final existing = await (select(syncQueue)
          ..where((tbl) =>
              tbl.entityType.equals(entityType) &
              tbl.entityId.equals(entityId) &
              tbl.actionType.equals(actionType.name) &
              (tbl.syncStatus.equals('pending') |
                  tbl.syncStatus.equals('failed'))))
        .getSingleOrNull();

    if (existing != null && actionType == SyncActionType.update) {
      // Trường vắng mặt nghĩa là "không đổi", nên thay hẳn payload là mất trường của lần
      // sửa trước. Xếp lại xuống cuối vì lần sửa này có thể trỏ tới bản ghi tạo sau nó.
      final merged = {
        ...jsonDecode(existing.payload) as Map<String, dynamic>,
        ...payload,
      };
      return transaction(() async {
        await (delete(syncQueue)..where((tbl) => tbl.id.equals(existing.id))).go();
        return insertSyncQueue(SyncQueueCompanion.insert(
          entityType: entityType,
          entityId: entityId,
          actionType: actionType.name,
          payload: jsonEncode(merged),
          priority: Value(priority),
          idempotencyKey: Value(existing.idempotencyKey),
        ));
      });
    }

    if (existing != null) {
      // Update payload and reset status if needed
      return (update(syncQueue)..where((tbl) => tbl.id.equals(existing.id)))
          .write(SyncQueueCompanion(
        payload: Value(jsonEncode(payload)),
        syncStatus: const Value('pending'),
        updatedAt: Value(DateTime.now()),
        errorMessage: const Value(null),
      ));
    }

    return insertSyncQueue(SyncQueueCompanion.insert(
      entityType: entityType,
      entityId: entityId,
      actionType: actionType.name,
      payload: jsonEncode(payload),
      syncStatus: const Value('pending'),
      priority: Value(priority),
      idempotencyKey: Value(idempotencyKey ?? '${entityType}_${entityId}_${actionType.name}_${DateTime.now().millisecondsSinceEpoch}'),
    ));
  }

  /// Xếp nhiều thao tác một lượt cho những bản ghi chắc chắn chưa có thao tác cùng loại
  /// trong hàng đợi. Xếp từng cái qua [queueForSync] thì mỗi cái dò lại cả bảng.
  Future<void> queueNew(
    String entityType,
    SyncActionType actionType,
    Map<String, Map<String, dynamic>> payloadById,
  ) =>
      batch((batch) => batch.insertAll(syncQueue, [
            for (final MapEntry(key: id, value: payload) in payloadById.entries)
              SyncQueueCompanion.insert(
                entityType: entityType,
                entityId: id,
                actionType: actionType.name,
                payload: jsonEncode(payload),
                idempotencyKey: Value('${entityType}_${id}_${actionType.name}'),
              ),
          ]));

  /// Get all pending items ordered by priority
  Future<List<SyncQueueEntry>> getPendingItems({int limit = 50}) async {
    final results = await (select(syncQueue)
          ..where((tbl) => tbl.syncStatus.equals('pending') | tbl.syncStatus.equals('failed'))
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.priority), (tbl) => OrderingTerm.asc(tbl.createdAt), (tbl) => OrderingTerm.asc(tbl.id)])
          ..limit(limit))
        .get();

    return results.map(_mapToEntry).toList();
  }

  /// Bản ghi này còn thao tác nào chưa gửi xong không.
  Future<bool> hasQueued(String entityType, String entityId) async {
    final rows = await (select(syncQueue)
          ..where((tbl) =>
              tbl.entityType.equals(entityType) &
              tbl.entityId.equals(entityId) &
              tbl.syncStatus.isIn(['pending', 'failed', 'syncing']))
          ..limit(1))
        .get();
    return rows.isNotEmpty;
  }

  /// Còn gì chưa tới server không, kể cả cái đang gửi dở.
  Future<bool> hasUnsent() async {
    final rows = await (select(syncQueue)
          ..where((tbl) => tbl.syncStatus.isIn(['pending', 'failed', 'syncing']))
          ..limit(1))
        .get();
    return rows.isNotEmpty;
  }

  /// Có thao tác nào chưa gửi xong mà thuộc bản ghi [id] hoặc trỏ tới nó không.
  Future<bool> hasQueuedMention(String id) async {
    final rows = await (select(syncQueue)
          ..where((tbl) =>
              (tbl.entityId.equals(id) | tbl.payload.contains(id)) &
              tbl.syncStatus.isIn(['pending', 'failed', 'syncing']))
          ..limit(1))
        .get();
    return rows.isNotEmpty;
  }

  /// App bị tắt đúng lúc đang gửi thì thao tác nằm lại ở "syncing", mà hàng đợi chỉ lấy
  /// pending/failed — không trả về thì nó không bao giờ được gửi nữa.
  Future<void> resetInterrupted() =>
      (update(syncQueue)..where((tbl) => tbl.syncStatus.equals('syncing')))
          .write(const SyncQueueCompanion(syncStatus: Value('pending')));

  /// Get a single sync queue entry by ID
  Future<SyncQueueEntry?> getSyncQueueItem(int id) async {
    final result = await (select(syncQueue)..where((tbl) => tbl.id.equals(id))).getSingleOrNull();
    return result != null ? _mapToEntry(result) : null;
  }

  /// Mark item as syncing
  Future<void> markAsSyncing(int id) {
    return (update(syncQueue)..where((tbl) => tbl.id.equals(id)))
        .write(SyncQueueCompanion(
      syncStatus: const Value('syncing'),
      updatedAt: Value(DateTime.now()),
    ));
  }

  /// Mark item as synced and record last sync time
  Future<void> markAsSynced(int id, {DateTime? lastSyncedAt}) {
    return (update(syncQueue)..where((tbl) => tbl.id.equals(id)))
        .write(SyncQueueCompanion(
      syncStatus: const Value('synced'),
      lastSyncedAt: Value(lastSyncedAt ?? DateTime.now()),
      updatedAt: Value(DateTime.now()),
      errorMessage: const Value(null),
    ));
  }

  /// Mark item as failed with error message
  Future<void> markAsFailed(int id, String errorMessage) {
    return (update(syncQueue)..where((tbl) => tbl.id.equals(id)))
        .write(SyncQueueCompanion(
      syncStatus: const Value('failed'),
      errorMessage: Value(errorMessage),
      updatedAt: Value(DateTime.now()),
    ));
  }

  /// Increment retry count for failed item
  Future<void> incrementRetryCount(int id) {
    return (update(syncQueue)..where((tbl) => tbl.id.equals(id)))
        .write(SyncQueueCompanion.custom(
      retryCount: syncQueue.retryCount + const Constant(1),
      updatedAt: Variable(DateTime.now()),
    ));
  }

  /// Mark item as deleted (soft delete for tracking)
  Future<void> markAsDeleted(int id) {
    return (update(syncQueue)..where((tbl) => tbl.id.equals(id)))
        .write(SyncQueueCompanion(
      syncStatus: const Value('deleted'),
      updatedAt: Value(DateTime.now()),
    ));
  }

  /// Delete synced items older than given date
  Future<int> cleanupSyncedItems({DateTime? olderThan}) async {
    final cutoff = olderThan ?? DateTime.now().subtract(const Duration(days: 7));
    return (delete(syncQueue)
          ..where((tbl) => tbl.syncStatus.equals('synced') & tbl.updatedAt.isSmallerThanValue(cutoff)))
        .go();
  }

  /// Get count of pending items
  Future<int> getPendingCount() async {
    final count = await (selectOnly(syncQueue)
          ..addColumns([syncQueue.id.count()])
          ..where(syncQueue.syncStatus.equals('pending') | syncQueue.syncStatus.equals('failed')))
        .map((row) => row.read(syncQueue.id.count()))
        .getSingle();
    return count ?? 0;
  }

  /// Get all unique entity types in queue
  Future<List<String>> getQueuedEntityTypes() async {
    final results = await (selectOnly(syncQueue)
          ..addColumns([syncQueue.entityType])
          ..groupBy([syncQueue.entityType]))
        .map((row) => row.read(syncQueue.entityType))
        .get();
    return results.whereType<String>().toList();
  }

  // ============ SYNC HISTORY OPERATIONS ============

  /// Record a sync operation in history
  Future<int> recordSyncHistory({
    required String entityType,
    required String entityId,
    required String actionType,
    required String syncStatus,
    String? errorMessage,
    int? durationMs,
  }) {
    return into(syncHistory).insert(SyncHistoryCompanion.insert(
      entityType: entityType,
      entityId: entityId,
      actionType: actionType,
      syncStatus: syncStatus,
      errorMessage: Value(errorMessage),
      durationMs: Value(durationMs),
    ));
  }

  /// Get recent sync history
  Future<List<SyncHistoryData>> getRecentHistory({int limit = 100}) async {
    return (select(syncHistory)
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.syncedAt)])
          ..limit(limit))
        .get();
  }

  /// Get failed syncs in history
  Future<List<SyncHistoryData>> getFailedHistory({int limit = 50}) async {
    return (select(syncHistory)
          ..where((tbl) => tbl.syncStatus.equals('failed'))
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.syncedAt)])
          ..limit(limit))
        .get();
  }

  // ============ SYNC METADATA OPERATIONS ============

  /// Update or insert sync metadata
  Future<void> updateSyncMetadata({
    required String entityType,
    required DateTime lastSyncedAt,
    required int itemsSynced,
    required String lastSyncStatus,
  }) {
    final row = SyncMetadataCompanion.insert(
      entityType: entityType,
      lastSyncedAt: lastSyncedAt,
      itemsSynced: Value(itemsSynced),
      lastSyncStatus: lastSyncStatus,
    );
    // Phải chỉ rõ cột: insertOnConflictUpdate dò trùng theo khoá chính (id tự tăng), nên
    // từ lần thứ hai trở đi luôn vỡ ràng buộc UNIQUE và mốc đồng bộ đứng yên mãi.
    return into(syncMetadata).insert(row,
        onConflict: DoUpdate((_) => row, target: [syncMetadata.entityType]));
  }

  Future<void> clearSyncMetadata(String entityType) =>
      (delete(syncMetadata)..where((tbl) => tbl.entityType.equals(entityType))).go();

  /// Get last sync metadata for an entity type
  /// Dòng giữ mốc đồng bộ của toàn bộ dữ liệu.
  static const String allData = 'all';

  /// Đã kéo dữ liệu về ít nhất một lần. Khi đó máy không có gì nghĩa là không có thật: đi hỏi
  /// server nữa thì mất mạng là ra màn lỗi, còn có mạng thì kéo lại đúng thứ vừa xoá mà chưa kịp gửi.
  Future<bool> hasSynced() async => await getSyncMetadata(allData) != null;

  Future<SyncMetadataData?> getSyncMetadata(String entityType) {
    return (select(syncMetadata)..where((tbl) => tbl.entityType.equals(entityType))).getSingleOrNull();
  }

  /// Bỏ mọi thao tác đang chờ của những bản ghi này, vì server chắc chắn không nhận nữa.
  Future<void> dropQueued(String entityType, Iterable<String> entityIds) =>
      (delete(syncQueue)
            ..where((tbl) => tbl.entityType.equals(entityType) & tbl.entityId.isIn(entityIds)))
          .go();

  /// Get all sync metadata
  Future<List<SyncMetadataData>> getAllSyncMetadata() {
    return select(syncMetadata).get();
  }

  // ============ HELPER METHODS ============

  SyncQueueEntry _mapToEntry(SyncQueueData data) {
    return SyncQueueEntry(
      id: data.id,
      entityType: data.entityType,
      entityId: data.entityId,
      actionType: SyncActionType.values.firstWhere(
        (e) => e.name == data.actionType,
        orElse: () => SyncActionType.create,
      ),
      payload: data.payload,
      status: SyncStatus.values.firstWhere(
        (e) => e.name == data.syncStatus,
        orElse: () => SyncStatus.pending,
      ),
      retryCount: data.retryCount,
      priority: data.priority,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      lastSyncedAt: data.lastSyncedAt,
      errorMessage: data.errorMessage,
      idempotencyKey: data.idempotencyKey,
    );
  }
}