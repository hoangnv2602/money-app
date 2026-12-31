import 'package:drift/drift.dart';

/// Ảnh đính kèm: bản chưa gửi lên, và bản đã tải về để xem lại lúc không có mạng.
///
/// Nằm chung trong SQLite chứ không ghi ra file, để bản web cũng chạy và đăng xuất là xoá cùng.
class PhotosTable extends Table {
  TextColumn get photoId => text()();
  TextColumn get transactionId => text()();

  /// Null khi xoá một ảnh chưa từng tải về máy này.
  BlobColumn get bytes => blob().nullable()();
  BoolColumn get isUploaded => boolean().withDefault(const Constant(false))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get cachedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {photoId};
}

/// Sync queue table for offline-first synchronization
class SyncQueue extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entityType => text().withLength(min: 1, max: 50)();
  TextColumn get entityId => text().withLength(min: 1, max: 100)();
  TextColumn get actionType => text().withLength(min: 1, max: 20)(); // create, update, delete
  TextColumn get payload => text()(); // JSON encoded data
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))(); // pending, syncing, synced, failed, deleted
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  IntColumn get priority => integer().withDefault(const Constant(0))(); // Higher = more priority
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();
  TextColumn get errorMessage => text().nullable()();
  TextColumn get idempotencyKey => text().nullable()(); // Prevent duplicate sync

  @override
  List<String> get customConstraints => [
    'UNIQUE(entity_type, entity_id, action_type, idempotency_key)',
  ];
}

/// Tracks sync history for debugging and analytics
class SyncHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get actionType => text()();
  TextColumn get syncStatus => text()(); // success, failed
  TextColumn get errorMessage => text().nullable()();
  IntColumn get durationMs => integer().nullable()();
  DateTimeColumn get syncedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Stores metadata about last sync for each entity type
class SyncMetadata extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entityType => text().unique()();
  DateTimeColumn get lastSyncedAt => dateTime()();
  IntColumn get itemsSynced => integer().withDefault(const Constant(0))();
  TextColumn get lastSyncStatus => text()(); // success, partial, failed
}
