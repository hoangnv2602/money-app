import 'dart:async';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/sync/dao/sync_dao.dart';
import '../../../../core/sync/sync_api.dart';
import '../../domain/repositories/transaction_photo_repository.dart';

class TransactionPhotoRepositoryImpl implements TransactionPhotoRepository {
  final AppDatabase _database;
  final SyncDao _outbox;
  final SyncApi _api;

  /// Thử gửi ngay nếu đang có mạng.
  final Future<void> Function()? onQueued;

  TransactionPhotoRepositoryImpl(this._database, this._outbox, this._api, {this.onQueued});

  $PhotosTableTable get _photos => _database.photosTable;

  @override
  Future<List<String>> idsOf(String transactionId) async {
    final transaction = await (_database.select(_database.transactionsTable)
          ..where((t) => t.transactionId.equals(transactionId)))
        .getSingleOrNull();
    if (transaction == null) return const [];

    // Không đọc cột ảnh: ở đây chỉ cần biết ảnh nào chưa gửi, ảnh nào đang chờ xoá.
    final local = await (_database.selectOnly(_photos)
          ..addColumns([_photos.photoId, _photos.isUploaded, _photos.isDeleted])
          ..where(_photos.transactionId.equals(transactionId))
          ..orderBy([OrderingTerm.asc(_photos.cachedAt), OrderingTerm.asc(_photos.rowId)]))
        .get();

    final removed = {
      for (final row in local)
        if (row.read(_photos.isDeleted)!) row.read(_photos.photoId)!,
    };
    return {
      ...splitPhotoIds(transaction.photoIds),
      for (final row in local)
        if (!row.read(_photos.isUploaded)!) row.read(_photos.photoId)!,
    }.difference(removed).toList();
  }

  @override
  Future<void> add(String transactionId, Uint8List bytes) async {
    final photoId = const Uuid().v4();

    await _database.transaction(() async {
      await _database.into(_photos).insert(PhotosTableCompanion.insert(
            photoId: photoId,
            transactionId: transactionId,
            bytes: Value(bytes),
          ));
      await _outbox.queueForSync(
        entityType: 'photo',
        entityId: photoId,
        actionType: SyncActionType.create,
        payload: {'transactionId': transactionId},
      );
    });
    unawaited(_flushQuietly());
  }

  @override
  Future<void> remove(String transactionId, String photoId) async {
    await _database.transaction(() async {
      final row = PhotosTableCompanion.insert(
        photoId: photoId,
        transactionId: transactionId,
        isDeleted: const Value(true),
      );
      await _database.into(_photos).insert(
            row.copyWith(isUploaded: const Value(true)),
            // Giữ nguyên isUploaded của dòng cũ: ảnh có thể đang được gửi dở.
            onConflict: DoUpdate((_) => const PhotosTableCompanion(isDeleted: Value(true)),
                target: [_photos.photoId]),
          );
      await _outbox.queueForSync(
        entityType: 'photo',
        entityId: photoId,
        actionType: SyncActionType.delete,
        payload: {'transactionId': transactionId},
      );
    });
    unawaited(_flushQuietly());
  }

  @override
  Future<Uint8List> load(String transactionId, String photoId) async {
    final row = await (_database.select(_photos)..where((p) => p.photoId.equals(photoId)))
        .getSingleOrNull();
    if (row?.bytes case final bytes?) return bytes;

    final bytes = await _api.downloadPhoto(transactionId, photoId);
    await _database.into(_photos).insert(
          PhotosTableCompanion.insert(
            photoId: photoId,
            transactionId: transactionId,
            bytes: Value(bytes),
            isUploaded: const Value(true),
          ),
          mode: InsertMode.insertOrIgnore,
        );
    return bytes;
  }

  Future<void> _flushQuietly() async {
    try {
      await onQueued?.call();
    } catch (_) {
      // Không có mạng là chuyện bình thường ở app offline-first.
    }
  }
}
