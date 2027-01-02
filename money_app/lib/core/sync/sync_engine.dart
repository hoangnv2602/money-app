import 'dart:convert';

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../errors/app_exception.dart';
import '../utils/app_log.dart';
import '../utils/money.dart';
import '../../features/budget/domain/entities/budget_period_type.dart';
import '../utils/calendar_date.dart';
import 'dao/sync_dao.dart';
import 'sync_api.dart';

/// Kết quả một lượt đồng bộ, để màn hình báo lại cho người dùng.
class SyncOutcome {
  final int pushed;
  final int pushFailed;
  final int pulled;
  final String? error;

  const SyncOutcome({
    this.pushed = 0,
    this.pushFailed = 0,
    this.pulled = 0,
    this.error,
  });

  bool get ok => error == null;
  bool get changedAnything => pushed > 0 || pulled > 0;
}

/// Đẩy thay đổi tại máy lên server rồi kéo thay đổi từ server về.
///
/// Thứ tự đẩy-trước-kéo là bắt buộc: kéo trước thì bản server (cũ hơn) ghi đè lên thay
/// đổi người dùng vừa tạo lúc offline mà chưa kịp gửi đi.
class SyncEngine {
  /// Số lần thử lại một thao tác trước khi bỏ qua nó.
  ///
  /// Có trần vì một thao tác hỏng do dữ liệu (ví đã bị xoá ở máy khác, danh mục không
  /// còn) sẽ hỏng mãi mãi — thử vô hạn là hàng đợi kẹt cứng và mọi thao tác xếp sau nó
  /// không bao giờ được gửi.
  static const int maxAttempts = 5;

  /// Khoá con trỏ đồng bộ trong bảng SyncMetadata.
  static const String _cursorKey = SyncDao.allData;

  /// Đánh dấu ví dùng chung nào đã được tải lịch sử, mỗi ví một dòng trong SyncMetadata.
  ///
  /// Không suy từ "ví đã có trong máy": kéo làm mới danh sách ví cũng ghi ví xuống, mà lúc
  /// đó giao dịch cũ của nó chưa về.
  static const String _sharedPrefix = 'shared:';

  final AppDatabase _database;
  final SyncDao _syncDao;
  final SyncApi _api;

  SyncEngine(this._database, this._syncDao, this._api);

  /// Mốc đồng bộ gần nhất, luôn ở UTC.
  ///
  /// Drift trả DateTime theo giờ máy; để nguyên thì mốc này mang nhãn local và mọi phép
  /// so sánh với giờ server về sau đều phải nhớ quy đổi — quên một chỗ là lệch múi giờ.
  Future<DateTime?> get cursor async {
    final row = await _syncDao.getSyncMetadata(_cursorKey);
    return row?.lastSyncedAt.toUtc();
  }

  Future<SyncOutcome> syncNow() async {
    try {
      final push = await pushPending();
      final pulled = await pull();

      return SyncOutcome(
        pushed: push.$1,
        pushFailed: push.$2,
        pulled: pulled,
      );
    } catch (e) {
      return SyncOutcome(error: e.toString());
    }
  }

  // ---------------------------------------------------------------- đẩy lên

  /// Gửi hàng đợi lên server, theo đúng thứ tự đã xếp.
  ///
  /// Trả về (số thao tác thành công, số thao tác bỏ cuộc).
  ///
  /// Mỗi lúc chỉ một lượt chạy: hai lượt chồng nhau cùng gửi một thao tác, và thao tác sau
  /// có thể vượt lên trước thao tác nó phụ thuộc.
  Future<(int, int)> pushPending() {
    if (_waiting case final waiting?) return waiting;

    final run = _running.then((_) {
      _waiting = null;
      return _push();
    });
    _waiting = run;
    _running = run.then((_) {}, onError: (_) {});
    return run;
  }

  Future<void> _running = Future.value();
  Future<(int, int)>? _waiting;

  static const int _batchSize = 200;

  /// Nhập từ file xếp hàng nghìn thao tác một lúc, nên gửi tới khi hết chứ không dừng ở lô
  /// đầu: phần còn lại sẽ nằm chờ tới lần mở app sau.
  Future<(int, int)> _push() async {
    await _syncDao.resetInterrupted();

    var done = 0;
    var gaveUp = 0;
    while (true) {
      final batch = await _pushBatch();
      done += batch.done;
      gaveUp += batch.gaveUp;
      if (!batch.hasMore) return (done, gaveUp);
    }
  }

  Future<({int done, int gaveUp, bool hasMore})> _pushBatch() async {
    final pending = await _syncDao.getPendingItems(limit: _batchSize);
    var interrupted = false;

    // Thứ tự là quan trọng: "tạo giao dịch" phải tới server trước "sửa giao dịch đó".
    // getPendingItems sắp theo độ ưu tiên trước nên phải tự sắp lại theo thứ tự xếp hàng.
    pending.sort((a, b) => a.id.compareTo(b.id));

    var done = 0;
    var gaveUp = 0;

    for (final item in pending) {
      if (item.entityType == 'photo' &&
          item.actionType == SyncActionType.create &&
          await _photoBytes(item) == null) {
        // Giao dịch đã bị xoá tại máy, ảnh đi theo rồi.
        await _syncDao.markAsDeleted(item.id);
        continue;
      }

      final request = _requestFor(item);

      if (request == null) {
        // Không biết gửi đi đâu thì giữ lại còn hơn xoá âm thầm.
        await _syncDao.markAsFailed(item.id, 'Không rõ cách gửi ${item.entityType}');
        gaveUp++;
        continue;
      }

      try {
        await _syncDao.markAsSyncing(item.id);
        if (await _photoBytes(item) case final bytes? when item.actionType == SyncActionType.create) {
          await _api.uploadPhoto(_transactionOf(item), item.entityId, bytes);
        } else {
          await _api.push(request.method, request.path, request.payload);
        }
        await _syncDao.markAsSynced(item.id, lastSyncedAt: DateTime.now());
        await _markRowSynced(item);
        done++;
      } catch (e) {
        final status = AppException.from(e).statusCode;

        if (item.actionType == SyncActionType.delete && status == 404) {
          // Máy khác đã xoá trước: kết quả đúng là điều người dùng muốn.
          await _syncDao.markAsSynced(item.id, lastSyncedAt: DateTime.now());
          await _markRowSynced(item);
          done++;
          continue;
        }

        if (status == 403 && item.entityType == 'transaction') {
          AppLog.error('Server từ chối giao dịch', e);
          await _dropForbiddenTransaction(item);
          gaveUp++;
          continue;
        }

        if (item.entityType == 'photo' &&
            _isRejected(status) &&
            // Giao dịch còn đang kẹt thì server chưa biết nó, không phải vì ảnh hỏng.
            !await _syncDao.hasQueued('transaction', _transactionOf(item))) {
          AppLog.error('Server từ chối ảnh đính kèm', e);
          await _syncDao.markAsDeleted(item.id);
          await _revertPhoto(item);
          gaveUp++;
          continue;
        }

        if (_isRejected(status) && _canRevert(item)) {
          AppLog.info('Server từ chối ${item.actionType.name} ${item.entityType}: $e');
          await _syncDao.markAsDeleted(item.id);
          await _revertRow(item, missing: status == 404);
          gaveUp++;
          continue;
        }

        // Không tới được server thì chưa phải lỗi của thao tác này. Đếm vào số lần thử thì mất mạng lâu một
        // chút là nó bị bỏ qua, và "sửa" lên server trước "tạo".
        if (AppException.from(e).isOffline) {
          await _syncDao.markAsFailed(item.id, e.toString());
          interrupted = true;
          break;
        }

        await _syncDao.incrementRetryCount(item.id);
        await _syncDao.markAsFailed(item.id, e.toString());

        if (item.retryCount + 1 >= maxAttempts) {
          gaveUp++;
          continue;
        }

        // Mạng hỏng thì những thao tác sau cũng hỏng; dừng lại để khỏi đốt pin và
        // để giữ nguyên thứ tự cho lần sau.
        interrupted = true;
        break;
      }
    }

    return (
      done: done,
      gaveUp: gaveUp,
      // Cả lô không gửi được cái nào thì lô sau lấy ra vẫn đúng những cái đó.
      hasMore: !interrupted && done > 0 && pending.length == _batchSize,
    );
  }

  /// Ánh xạ một thao tác trong hàng đợi thành lời gọi HTTP.
  _PushRequest? _requestFor(SyncQueueEntry item) {
    final path = switch (item.entityType) {
      'photo' => '/transactions/${_transactionOf(item)}/photos',
      'transaction' => '/transactions',
      'transfer' => '/transactions/transfer',
      'wallet' => '/wallets',
      'budget' => '/budgets',
      'category' => '/categories',
      'reminder' => '/reminders',
      'event' => '/events',
      'recurring' => '/recurring-transactions',
      _ => null,
    };

    if (path == null) return null;

    // Hàng đợi lưu payload dạng chuỗi JSON.
    final payload = item.payload.isEmpty
        ? null
        : jsonDecode(item.payload) as Map<String, dynamic>;

    return switch (item.actionType) {
      SyncActionType.create => _PushRequest('POST', path, payload),
      SyncActionType.update =>
        _PushRequest('PUT', '$path/${item.entityId}', payload),
      SyncActionType.delete => _PushRequest('DELETE', '$path/${item.entityId}', null),
    };
  }

  static String _transactionOf(SyncQueueEntry item) =>
      item.payloadAsMap['transactionId'] as String;

  Future<Uint8List?> _photoBytes(SyncQueueEntry item) async {
    if (item.entityType != 'photo') return null;
    final photo = await (_database.select(_database.photosTable)
          ..where((p) => p.photoId.equals(item.entityId)))
        .getSingleOrNull();
    return photo?.bytes;
  }

  Future<void> _revertPhoto(SyncQueueEntry item) async {
    final table = _database.photosTable;
    if (item.actionType == SyncActionType.create) {
      await (_database.delete(table)..where((p) => p.photoId.equals(item.entityId))).go();
    } else {
      await (_database.update(table)..where((p) => p.photoId.equals(item.entityId)))
          .write(const PhotosTableCompanion(isDeleted: Value(false)));
    }
  }

  /// Ghi luôn vào giao dịch, không chờ lượt kéo về: giữa hai lượt ảnh vẫn phải hiện đúng.
  Future<void> _markPhotoSynced(SyncQueueEntry item) => _database.transaction(() async {
        final photos = _database.photosTable;
        final transactions = _database.transactionsTable;
        final transaction = await (_database.select(transactions)
              ..where((t) => t.transactionId.equals(_transactionOf(item))))
            .getSingleOrNull();
        final ids = splitPhotoIds(transaction?.photoIds ?? '').toSet();

        if (item.actionType == SyncActionType.create) {
          ids.add(item.entityId);
          await (_database.update(photos)..where((p) => p.photoId.equals(item.entityId)))
              .write(const PhotosTableCompanion(isUploaded: Value(true)));
        } else {
          ids.remove(item.entityId);
          await (_database.delete(photos)..where((p) => p.photoId.equals(item.entityId))).go();
        }
        await (_database.update(transactions)
              ..where((t) => t.transactionId.equals(_transactionOf(item))))
            .write(TransactionsTableCompanion(photoIds: Value(ids.join(','))));
      });

  /// Số ảnh đã tải về được giữ lại để xem lúc mất mạng.
  static const int _cachedPhotoLimit = 100;

  /// Bỏ ảnh của giao dịch không còn trong máy và những ảnh xem đã lâu. Ảnh chưa gửi của giao
  /// dịch còn sống thì không bao giờ động tới.
  Future<void> _prunePhotos() async {
    final photos = _database.photosTable;
    final transactions = _database.transactionsTable;
    final alive = _database.selectOnly(transactions)..addColumns([transactions.transactionId]);
    await (_database.delete(photos)..where((p) => p.transactionId.isNotInQuery(alive))).go();

    final kept = _database.selectOnly(photos)
      ..addColumns([photos.photoId])
      ..where(photos.isUploaded.equals(true))
      ..orderBy([OrderingTerm.desc(photos.cachedAt)])
      ..limit(_cachedPhotoLimit);
    await (_database.delete(photos)
          ..where((p) =>
              p.isUploaded.equals(true) & p.isDeleted.equals(false) & p.photoId.isNotInQuery(kept)))
        .go();
  }

  /// Server đã trả lời và không nhận; gửi lại y nguyên thì vẫn bị từ chối.
  static bool _isRejected(int? status) =>
      status != null && status >= 400 && status < 500 && !const {401, 408, 429}.contains(status);

  /// Sửa/xoá bị từ chối thì trả về đúng bản trên server. Tạo mới thì không: đó là bản duy
  /// nhất của thứ người dùng đã gõ, giữ lại và thử tiếp.
  static bool _canRevert(SyncQueueEntry item) =>
      item.actionType != SyncActionType.create &&
      (const {'category', 'reminder', 'recurring', 'event'}.contains(item.entityType) ||
          (item.actionType == SyncActionType.update &&
              const {'wallet', 'budget'}.contains(item.entityType)));

  /// Chủ ví vừa gỡ quyền ghi, trong khi máy này còn thao tác chưa gửi. Gửi lại bao nhiêu
  /// lần cũng vậy, mà để đó thì nó chặn mọi thao tác xếp sau.
  Future<void> _dropForbiddenTransaction(SyncQueueEntry item) async {
    await _syncDao.dropQueued(item.entityType, [item.entityId]);
    await (_database.delete(_database.transactionsTable)
          ..where((t) => t.transactionId.equals(item.entityId)))
        .go();
    // Sửa/xoá bị từ chối thì bản trên server không đổi, phải kéo lại từ đầu mới có.
    await _syncDao.clearSyncMetadata(_cursorKey);
  }

  Future<void> _revertRow(SyncQueueEntry item, {required bool missing}) async {
    if (item.entityType case 'wallet' || 'budget') {
      if (missing) {
        // Máy khác đã xoá, mà bia mộ có thể đã về và bị bỏ qua vì dòng này chưa đồng bộ.
        await _deleteRow(item);
        return;
      }
      await _markRowSynced(item);
      await _syncDao.clearSyncMetadata(_cursorKey);
      return;
    }

    if (item.entityType == 'category') {
      await (_database.update(_database.categoriesTable)
            ..where((t) => t.categoryId.equals(item.entityId)))
          .write(const CategoriesTableCompanion(isSynced: Value(true), isDeleted: Value(false)));
      // Bản trên server không đổi nên không nằm trong gói thay đổi; phải kéo lại từ đầu.
      await _syncDao.clearSyncMetadata(_cursorKey);
      return;
    }

    // Lượt tải danh sách kế tiếp thay mọi dòng đã đánh dấu đồng bộ bằng bản của server.
    await _updateCached(item, const CachedRecordsTableCompanion(
      isSynced: Value(true),
      isDeleted: Value(false),
    ));
  }

  Future<void> _deleteRow(SyncQueueEntry item) async {
    await _syncDao.dropQueued(item.entityType, [item.entityId]);
    if (item.entityType == 'wallet') {
      await (_database.delete(_database.walletsTable)
            ..where((t) => t.walletId.equals(item.entityId)))
          .go();
    } else {
      await (_database.delete(_database.budgetsTable)
            ..where((t) => t.budgetId.equals(item.entityId)))
          .go();
    }
  }

  Future<void> _updateCached(SyncQueueEntry item, CachedRecordsTableCompanion change) =>
      (_database.update(_database.cachedRecordsTable)
            ..where((t) =>
                t.entityType.equals(item.entityType) & t.recordId.equals(item.entityId)))
          .write(change);

  Future<void> _markRowSynced(SyncQueueEntry item) async {
    if (item.entityType == 'photo') return _markPhotoSynced(item);

    // Còn thao tác khác của bản ghi này đang chờ: đánh dấu xong lúc này là lượt kéo về
    // ghi đè mất nó.
    if (await _syncDao.hasQueued(item.entityType, item.entityId)) return;

    switch (item.entityType) {
      case 'transaction':
        await (_database.update(_database.transactionsTable)
              ..where((t) => t.transactionId.equals(item.entityId)))
            .write(const TransactionsTableCompanion(isSynced: Value(true)));
      case 'transfer':
        // Mã nhóm là id vế đi, nên một điều kiện là đủ cả cặp.
        await (_database.update(_database.transactionsTable)
              ..where((t) => t.transferGroupId.equals(item.entityId)))
            .write(const TransactionsTableCompanion(isSynced: Value(true)));
      case 'wallet':
        await (_database.update(_database.walletsTable)
              ..where((t) => t.walletId.equals(item.entityId)))
            .write(const WalletsTableCompanion(isSynced: Value(true)));
      case 'budget':
        await (_database.update(_database.budgetsTable)
              ..where((t) => t.budgetId.equals(item.entityId)))
            .write(const BudgetsTableCompanion(isSynced: Value(true)));
      case 'category':
        if (item.actionType == SyncActionType.delete) {
          await (_database.delete(_database.categoriesTable)
                ..where((t) => t.categoryId.equals(item.entityId)))
              .go();
        } else {
          await (_database.update(_database.categoriesTable)
                ..where((t) => t.categoryId.equals(item.entityId)))
              .write(const CategoriesTableCompanion(isSynced: Value(true)));
        }
      case 'reminder' || 'recurring' || 'event':
        if (item.actionType == SyncActionType.delete) {
          await (_database.delete(_database.cachedRecordsTable)
                ..where((t) =>
                    t.entityType.equals(item.entityType) & t.recordId.equals(item.entityId)))
              .go();
        } else {
          await _updateCached(item, const CachedRecordsTableCompanion(isSynced: Value(true)));
        }
    }
  }

  // ------------------------------------------------------------------ kéo về

  /// Kéo thay đổi từ server về, lặp cho tới khi server báo hết.
  ///
  /// Trả về số bản ghi đã áp.
  Future<int> pull() async {
    var applied = 0;
    var since = await cursor;

    // Trần vòng lặp: server báo hasMore mà con trỏ không tiến thì đây là vòng vô hạn,
    // thà dừng lại và để lần sau đồng bộ tiếp còn hơn treo app.
    for (var round = 0; round < 50; round++) {
      final changes = await _api.getChanges(since);

      final shares = await _reconcileShares(changes.sharedWallets);
      applied += shares.removed;

      if (shares.added && since != null) {
        // Vừa được chia sẻ thêm ví: giao dịch cũ của nó nằm trước mốc này, hỏi tiếp từ mốc
        // này thì không bao giờ thấy. Tải lại từ đầu, việc hiếm khi xảy ra.
        since = null;
        continue;
      }

      applied += await _apply(changes);

      final next = changes.serverTime;
      await _syncDao.updateSyncMetadata(
        entityType: _cursorKey,
        lastSyncedAt: next,
        itemsSynced: applied,
        lastSyncStatus: 'success',
      );

      if (!changes.hasMore) break;
      if (since != null && !next.isAfter(since)) break;

      since = next;
    }

    await _prunePhotos();
    return applied;
  }

  /// So danh sách ví dùng chung của server với những ví máy này đã tải.
  Future<({bool added, int removed})> _reconcileShares(List<SharedWallet>? shared) async {
    if (shared == null) return (added: false, removed: 0);

    return _database.transaction(() async {
      final current = {for (final s in shared) s.walletId};
      final known = {
        for (final row in await _syncDao.getAllSyncMetadata())
          if (row.entityType.startsWith(_sharedPrefix))
            row.entityType.substring(_sharedPrefix.length),
      };

      // Làm mới danh sách ví có thể đã ghi ví xuống trước khi có dấu; bị gỡ đúng lúc đó mà
      // chỉ nhìn dấu thì ví nằm lại mãi.
      final wallets = _database.walletsTable;
      final stored = await (_database.select(wallets)
            ..where((t) => t.sharePermission.isNotNull()))
          .get();

      final removed = {...known, for (final row in stored) row.walletId}.difference(current);
      for (final walletId in removed) {
        await _forgetSharedWallet(walletId);
      }
      if (removed.isNotEmpty) {
        final owners = {for (final s in shared) s.ownerId};
        await (_database.delete(_database.categoriesTable)
              ..where((t) => t.ownerId.isNotNull() & t.ownerId.isNotIn(owners)))
            .go();
      }

      final added = current.difference(known);
      for (final walletId in added) {
        await _syncDao.updateSyncMetadata(
          entityType: '$_sharedPrefix$walletId',
          lastSyncedAt: DateTime.now(),
          itemsSynced: 0,
          lastSyncStatus: 'success',
        );
      }
      // Cùng một transaction với dấu ở trên: mất mạng giữa chừng thì lượt sau tải tiếp từ
      // chỗ dở, không phải bắt đầu lại.
      if (added.isNotEmpty) await _syncDao.clearSyncMetadata(_cursorKey);

      return (added: added.isNotEmpty, removed: removed.length);
    });
  }

  /// Bị gỡ khỏi ví, tự rời, hoặc chủ ví xoá ví. Kể cả giao dịch chưa gửi được cũng bỏ:
  /// không còn quyền thì server không nhận nữa.
  Future<void> _forgetSharedWallet(String walletId) async {
    final transactions = _database.transactionsTable;
    final rows = await (_database.select(transactions)
          ..where((t) => t.walletId.equals(walletId)))
        .get();

    await _syncDao.dropQueued('transaction', [for (final row in rows) row.transactionId]);
    await (_database.delete(transactions)..where((t) => t.walletId.equals(walletId))).go();
    await (_database.delete(_database.walletsTable)..where((t) => t.walletId.equals(walletId)))
        .go();
    await _syncDao.clearSyncMetadata('$_sharedPrefix$walletId');
  }

  /// Quyền và tên chủ ví không nằm trong bản ghi ví, và đổi quyền không làm ví "thay đổi",
  /// nên lượt nào cũng phải so lại. Chỉ ghi khi khác: ghi là màn hình nạp lại.
  Future<int> _applyShares(List<SharedWallet> shared) async {
    final table = _database.walletsTable;
    var changed = 0;

    for (final share in shared) {
      final row = await (_database.select(table)
            ..where((t) => t.walletId.equals(share.walletId)))
          .getSingleOrNull();
      if (row == null ||
          (row.sharePermission == share.permission &&
              row.ownerName == share.ownerName &&
              row.customerId == share.ownerId)) {
        continue;
      }

      await (_database.update(table)..where((t) => t.walletId.equals(share.walletId))).write(
        WalletsTableCompanion(
          sharePermission: Value(share.permission),
          ownerName: Value(share.ownerName),
          customerId: Value(share.ownerId),
        ),
      );
      changed++;
    }

    return changed;
  }

  Future<int> _apply(SyncChanges changes) async {
    var count = 0;

    await _database.transaction(() async {
      for (final item in changes.wallets) {
        await _applyWallet(item);
        count++;
      }
      count += await _applyShares(changes.sharedWallets ?? const []);
      for (final item in changes.categories) {
        await _applyCategory(item);
        count++;
      }
      for (final item in changes.transactions) {
        await _applyTransaction(item);
        count++;
      }
      for (final item in changes.budgets) {
        await _applyBudget(item);
        count++;
      }
    });

    return count;
  }

  Future<void> _applyWallet(SyncItem item) async {
    final table = _database.walletsTable;
    final local = await (_database.select(table)
          ..where((t) => t.walletId.equals(item.id)))
        .getSingleOrNull();

    // Bản ghi tại máy chưa đẩy lên được thì không ghi đè bằng bản của server: người
    // dùng sửa lúc offline mà bị bản server đè lên là mất thay đổi, im lặng.
    if (local != null && !local.isSynced) return;

    if (item.isDeleted) {
      await (_database.delete(table)..where((t) => t.walletId.equals(item.id))).go();
      return;
    }

    final data = item.data!;
    final companion = WalletsTableCompanion.insert(
      walletId: item.id,
      name: data['name'] as String,
      initialBalance: Value(Money.toStorage((data['initialBalance'] as num).toDouble())),
      currency: Value(data['currency'] as String? ?? 'VND'),
      color: Value(data['color'] as String?),
      icon: Value(data['icon'] as String?),
      walletType: Value(data['walletType'] as int? ?? 1),
      bankName: Value(data['bankName'] as String?),
      note: Value(data['note'] as String?),
      isDefault: Value(data['isDefault'] as bool? ?? false),
      isActive: Value(data['isActive'] as bool? ?? true),
      excludeFromTotal: Value(data['excludeFromTotal'] as bool? ?? false),
      createdAt: Value(DateTime.parse(data['createdAt'] as String)),
      targetAmount: Value(
        (data['targetAmount'] as num?) == null
            ? null
            : Money.toStorage((data['targetAmount'] as num).toDouble()),
      ),
      targetDate: Value(
        data['targetDate'] == null ? null : CalendarDate.parse(data['targetDate'] as String),
      ),
      creditLimit: Value(
        (data['creditLimit'] as num?) == null
            ? null
            : Money.toStorage((data['creditLimit'] as num).toDouble()),
      ),
      statementDay: Value(data['statementDay'] as int?),
      paymentDueDay: Value(data['paymentDueDay'] as int?),
      sortOrder: Value(data['sortOrder'] as int?),
      hiddenCategoryIds:
          Value((data['hiddenCategoryIds'] as List<dynamic>? ?? const []).join(',')),
      remoteUpdatedAt: Value(item.updatedAt),
    );

    await _database.into(table).insert(companion,
        onConflict: DoUpdate((_) => companion, target: [table.walletId]));
  }

  Future<void> _applyCategory(SyncItem item) async {
    final table = _database.categoriesTable;
    final local = await (_database.select(table)
          ..where((t) => t.categoryId.equals(item.id)))
        .getSingleOrNull();

    if (local != null && !local.isSynced) return;

    if (item.isDeleted) {
      await (_database.delete(table)..where((t) => t.categoryId.equals(item.id))).go();
      return;
    }

    final data = item.data!;
    final companion = CategoriesTableCompanion.insert(
      categoryId: item.id,
      name: data['name'] as String,
      icon: Value(data['icon'] as String?),
      color: Value(data['color'] as String?),
      type: data['transactionType'] as int,
      // Trước đây quên gửi hai trường này xuống nên đồng bộ xong danh mục lại mất
      // nhóm/cha — chỉ đúng khi tải lại toàn bộ qua CategoryRepositoryImpl._refresh.
      groupName: Value(data['categoryGroupName'] as String?),
      parentCategoryId: Value(data['parentCategoryId'] as String?),
      parentCategoryName: Value(data['parentCategoryName'] as String?),
      isActive: Value(data['isActive'] as bool? ?? true),
      isSystem: Value(data['isSystem'] as bool? ?? true),
      ownerId: Value(data['ownerId'] as String?),
      createdAt: Value(DateTime.parse(data['createdAt'] as String)),
      remoteUpdatedAt: Value(item.updatedAt),
    );

    await _database.into(table).insert(companion,
        onConflict: DoUpdate((_) => companion, target: [table.categoryId]));
  }

  Future<void> _applyTransaction(SyncItem item) async {
    final table = _database.transactionsTable;
    final local = await (_database.select(table)
          ..where((t) => t.transactionId.equals(item.id)))
        .getSingleOrNull();

    if (local != null && !local.isSynced) return;

    if (item.isDeleted) {
      await (_database.delete(table)..where((t) => t.transactionId.equals(item.id))).go();
      return;
    }

    final data = item.data!;
    final companion = TransactionsTableCompanion.insert(
      transactionId: item.id,
      walletId: data['walletId'] as String,
      categoryId: Value(data['categoryId'] as String?),
      description: data['description'] as String,
      amount: Money.toStorage((data['amount'] as num).toDouble()),
      transactionType: data['transactionType'] as int,
      transactionDate: DateTime.parse(data['transactionDate'] as String),
      note: Value(data['note'] as String?),
      counterparty: Value(data['counterparty'] as String?),
      dueDate: Value(switch (data['dueDate']) {
        final String date => CalendarDate.parse(date),
        _ => null,
      }),
      transferGroupId: Value(data['transferGroupId'] as String?),
      counterWalletId: Value(data['counterWalletId'] as String?),
      createdByName: Value(data['createdByName'] as String?),
      excludeFromReport: Value(data['excludeFromReport'] as bool? ?? false),
      eventId: Value(data['eventId'] as String?),
      photoIds: Value((data['photoIds'] as List<dynamic>? ?? const []).join(',')),
      isRecurring: Value(data['isRecurring'] as bool? ?? false),
      createdAt: Value(DateTime.parse(data['createdAt'] as String)),
      remoteUpdatedAt: Value(item.updatedAt),
    );

    await _database.into(table).insert(companion,
        onConflict: DoUpdate((_) => companion, target: [table.transactionId]));
  }

  Future<void> _applyBudget(SyncItem item) async {
    final table = _database.budgetsTable;
    final local = await (_database.select(table)
          ..where((t) => t.budgetId.equals(item.id)))
        .getSingleOrNull();

    if (local != null && !local.isSynced) return;

    if (item.isDeleted) {
      await (_database.delete(table)..where((t) => t.budgetId.equals(item.id))).go();
      return;
    }

    final data = item.data!;
    final companion = BudgetsTableCompanion.insert(
      budgetId: item.id,
      name: data['name'] as String,
      walletId: Value(data['walletId'] as String?),
      categoryId: Value(data['categoryId'] as String?),
      extraCategoryIds: Value((data['extraCategoryIds'] as List?)?.join(',') ?? ''),
      isRemaining: Value(data['isRemaining'] as bool? ?? false),
      amount: Money.toStorage((data['amount'] as num).toDouble()),
      currency: Value(data['currency'] as String? ?? 'VND'),
      periodType: Value(data['periodType'] as int? ?? BudgetPeriodType.month.value),
      startDate: CalendarDate.parse(data['startDate'] as String),
      endDate: CalendarDate.parse(data['endDate'] as String),
      isRecurring: Value(data['isRecurring'] as bool? ?? false),
      isActive: Value(data['isActive'] as bool? ?? true),
      createdAt: Value(DateTime.parse(data['createdAt'] as String)),
      remoteUpdatedAt: Value(item.updatedAt),
    );

    await _database.into(table).insert(companion,
        onConflict: DoUpdate((_) => companion, target: [table.budgetId]));
  }
}

/// Một lời gọi HTTP suy ra từ thao tác trong hàng đợi.
class _PushRequest {
  final String method;
  final String path;
  final Map<String, dynamic>? payload;

  const _PushRequest(this.method, this.path, this.payload);
}
