import 'dart:convert';

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'dao/sync_dao.dart';

/// Bản sao trong máy của những danh sách không cần cộng tiền hay lọc bằng SQL (nhắc nhở,
/// giao dịch định kỳ, nhóm danh mục): lưu nguyên JSON, khỏi dựng một bảng cho mỗi loại.
class RecordCache {
  final AppDatabase _database;
  final SyncDao _syncDao;

  RecordCache(this._database, this._syncDao);

  $CachedRecordsTableTable get _table => _database.cachedRecordsTable;

  /// Đã từng tải được danh sách này chưa. Phân biệt "không có gì" với "chưa biết".
  Future<bool> hasSnapshot(String type) async => await _syncDao.getSyncMetadata(type) != null;

  /// Như [read], nhưng null khi máy chưa từng tải danh sách này.
  Future<List<Map<String, dynamic>>?> readKnown(String type) async {
    final records = await read(type);
    return records.isNotEmpty || await hasSnapshot(type) ? records : null;
  }

  Future<List<Map<String, dynamic>>> read(String type) async {
    final rows = await (_database.select(_table)
          ..where((t) => t.entityType.equals(type) & t.isDeleted.equals(false))
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();

    return [for (final row in rows) jsonDecode(row.json) as Map<String, dynamic>];
  }

  /// Đọc lại mỗi khi danh sách đổi, dù do người dùng sửa hay do vừa tải về.
  Stream<List<Map<String, dynamic>>> watch(String type) => (_database.select(_table)
        ..where((t) => t.entityType.equals(type) & t.isDeleted.equals(false)))
      .watch()
      .map((rows) => [for (final row in rows) jsonDecode(row.json) as Map<String, dynamic>]);

  Future<Map<String, dynamic>?> find(String type, String id) async {
    final row = await (_database.select(_table)
          ..where((t) => t.entityType.equals(type) & t.recordId.equals(id)))
        .getSingleOrNull();

    return row == null ? null : jsonDecode(row.json) as Map<String, dynamic>;
  }

  /// Thay bằng danh sách server vừa trả, trừ những bản ghi máy này sửa mà chưa gửi được:
  /// server chưa biết tới thay đổi đó, chép đè là mất.
  Future<void> replaceAll(String type, Iterable<Map<String, dynamic>> records) async {
    await _database.transaction(() async {
      await (_database.delete(_table)
            ..where((t) => t.entityType.equals(type) & t.isSynced.equals(true)))
          .go();

      for (final json in records) {
        await _database.into(_table).insert(
              CachedRecordsTableCompanion.insert(
                entityType: type,
                recordId: json['id'] as String,
                json: jsonEncode(json),
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }

      await _syncDao.updateSyncMetadata(
        entityType: type,
        lastSyncedAt: DateTime.now(),
        itemsSynced: records.length,
        lastSyncStatus: 'success',
      );
    });
  }

  /// Ghi một thay đổi chưa gửi được lên server.
  Future<void> putUnsynced(String type, Map<String, dynamic> json) =>
      _put(type, json, isSynced: false);

  /// Ghi bản server vừa nhận, khỏi phải tải lại cả danh sách.
  Future<void> putSynced(String type, Map<String, dynamic> json) =>
      _put(type, json, isSynced: true);

  Future<void> remove(String type, String id) => (_database.delete(_table)
        ..where((t) => t.entityType.equals(type) & t.recordId.equals(id)))
      .go();

  Future<void> _put(String type, Map<String, dynamic> json, {required bool isSynced}) async {
    final companion = CachedRecordsTableCompanion.insert(
      entityType: type,
      recordId: json['id'] as String,
      json: jsonEncode(json),
      isSynced: Value(isSynced),
    );

    await _database.into(_table).insert(companion,
        onConflict: DoUpdate((_) => companion, target: [_table.entityType, _table.recordId]));
  }

  Future<void> markDeleted(String type, String id) => (_database.update(_table)
        ..where((t) => t.entityType.equals(type) & t.recordId.equals(id)))
      .write(const CachedRecordsTableCompanion(isDeleted: Value(true), isSynced: Value(false)));
}
