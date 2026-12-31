import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/errors/app_exception.dart';
import 'package:money_app/core/sync/dao/sync_dao.dart';
import 'package:money_app/core/sync/sync_api.dart';
import 'package:money_app/core/sync/sync_engine.dart';
import 'package:money_app/features/transaction/data/datasources/transaction_local_datasource.dart';
import 'package:money_app/features/transaction/data/repositories/transaction_photo_repository_impl.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';
import 'package:money_app/features/transaction/presentation/widgets/photo_widgets.dart';

final _jpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 1, 2, 3]);

class _Server implements SyncApi {
  bool online = true;
  int? rejectPhotosWith;
  final calls = <String>[];
  final photos = <String, Uint8List>{};
  SyncChanges? next;

  void _requireNetwork() {
    if (!online) throw const AppException('Không có mạng');
  }

  @override
  Future<SyncChanges> getChanges(DateTime? since) async {
    _requireNetwork();
    final changes = next ?? SyncChanges(serverTime: DateTime.utc(2026, 12, 31));
    next = null;
    return changes;
  }

  @override
  Future<void> push(String method, String path, Map<String, dynamic>? payload) async {
    _requireNetwork();
    calls.add('$method $path');
  }

  @override
  Future<void> uploadPhoto(String transactionId, String photoId, Uint8List bytes) async {
    _requireNetwork();
    if (rejectPhotosWith case final code?) throw AppException('Không nhận', statusCode: code);
    calls.add('PHOTO $transactionId');
    photos[photoId] = bytes;
  }

  @override
  Future<Uint8List> downloadPhoto(String transactionId, String photoId) async {
    _requireNetwork();
    calls.add('GET $photoId');
    return photos[photoId]!;
  }
}

void main() {
  late AppDatabase db;
  late SyncDao dao;
  late _Server server;
  late SyncEngine engine;
  late TransactionPhotoRepositoryImpl photos;
  late TransactionLocalDataSourceImpl local;

  Future<void> addTransaction(String id, {bool queued = false}) async {
    await local.saveTransaction(
      Transaction(
        id: id,
        walletId: 'w',
        description: 'Ăn trưa',
        amount: 50000,
        type: TransactionType.expense,
        transactionDate: DateTime(2026, 12, 30),
        createdAt: DateTime(2026, 12, 30),
      ),
      isSynced: !queued,
    );
    if (queued) {
      await dao.queueForSync(
        entityType: 'transaction',
        entityId: id,
        actionType: SyncActionType.create,
        payload: {'id': id},
      );
    }
  }

  SyncChanges withTransaction(String id, List<String> photoIds) => SyncChanges(
        serverTime: DateTime.utc(2026, 12, 31),
        transactions: [
          SyncItem(id: id, isDeleted: false, updatedAt: DateTime.utc(2026, 12, 31), data: {
            'walletId': 'w',
            'description': 'Ăn trưa',
            'amount': 50000,
            'transactionType': 2,
            'transactionDate': '2026-12-30T05:00:00Z',
            'createdAt': '2026-12-30T05:00:00Z',
            'photoIds': photoIds,
          }),
        ],
      );

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = SyncDao(db);
    server = _Server();
    engine = SyncEngine(db, dao, server);
    photos = TransactionPhotoRepositoryImpl(db, dao, server);
    local = TransactionLocalDataSourceImpl(db);
  });

  tearDown(() => db.close());

  test('đính kèm lúc mất mạng: xem được ngay, có mạng thì gửi sau giao dịch', () async {
    server.online = false;
    await addTransaction('tx', queued: true);
    await photos.add('tx', _jpeg);
    await engine.syncNow();

    final id = (await photos.idsOf('tx')).single;
    expect(await photos.load('tx', id), _jpeg);

    server.online = true;
    await engine.syncNow();

    expect(server.calls, ['POST /transactions', 'PHOTO tx']);
    expect(server.photos[id], _jpeg);
    expect(await photos.idsOf('tx'), [id]);
  });

  test('server trả giao dịch chưa có ảnh thì ảnh đang chờ gửi không biến mất', () async {
    await addTransaction('tx');
    server.online = false;
    await photos.add('tx', _jpeg);
    server
      ..online = true
      ..next = withTransaction('tx', const []);
    await engine.pull();

    expect(await photos.idsOf('tx'), hasLength(1));
  });

  test('ảnh thêm ở máy khác: hiện sau khi đồng bộ, tải một lần rồi xem được lúc mất mạng',
      () async {
    server
      ..photos['p1'] = _jpeg
      ..next = withTransaction('tx', ['p1']);
    await engine.pull();

    expect(await photos.idsOf('tx'), ['p1']);
    expect(await photos.load('tx', 'p1'), _jpeg);
    server.online = false;
    expect(await photos.load('tx', 'p1'), _jpeg);
    expect(server.calls, ['GET p1']);
  });

  test('bỏ ảnh chưa từng tải về máy: ẩn ngay và gửi lệnh xoá', () async {
    server.next = withTransaction('tx', ['p1', 'p2']);
    await engine.pull();
    await photos.remove('tx', 'p1');
    expect(await photos.idsOf('tx'), ['p2']);

    await engine.pushPending();
    expect(server.calls, ['DELETE /transactions/tx/photos/p1']);
    expect(await photos.idsOf('tx'), ['p2']);
    expect(await db.select(db.photosTable).get(), isEmpty);
  });

  test('server từ chối ảnh thì bỏ ảnh, các thao tác sau vẫn đi tiếp', () async {
    await addTransaction('tx');
    server.rejectPhotosWith = 400;
    await photos.add('tx', _jpeg);
    await dao.queueForSync(
      entityType: 'wallet',
      entityId: 'w',
      actionType: SyncActionType.update,
      payload: {'name': 'Ví'},
    );
    await engine.pushPending();

    expect(server.calls, ['PUT /wallets/w']);
    expect(await photos.idsOf('tx'), isEmpty);
    expect(await dao.getPendingCount(), 0);
  });

  test('xoá giao dịch thì ảnh chưa gửi đi theo, không gửi lên nữa', () async {
    await addTransaction('tx');
    await photos.add('tx', _jpeg);
    await local.deleteTransaction('tx');
    await engine.pushPending();

    expect(server.calls, isEmpty);
    expect(await db.select(db.photosTable).get(), isEmpty);
  });

  test('dọn ảnh: bỏ ảnh của giao dịch không còn và ảnh cũ, giữ ảnh chưa gửi', () async {
    await addTransaction('tx');
    server.online = false;
    await photos.add('tx', _jpeg);
    await db.batch((batch) => batch.insertAll(db.photosTable, [
          PhotosTableCompanion.insert(
              photoId: 'mồ côi', transactionId: 'đã xoá', isUploaded: const Value(true)),
          for (var i = 0; i < 105; i++)
            PhotosTableCompanion.insert(
              photoId: 'p$i',
              transactionId: 'tx',
              isUploaded: const Value(true),
              cachedAt: Value(DateTime(2026).add(Duration(minutes: i))),
            ),
        ]));
    server.online = true;
    await engine.pull();

    final left = {for (final row in await db.select(db.photosTable).get()) row.photoId};
    expect(left, hasLength(101));
    expect(left, isNot(contains('mồ côi')));
    expect(left, isNot(contains('p4')));
    expect(left, contains('p5'));
  });

  test('chỉ nhận đúng ảnh JPG, PNG, WebP và không quá nặng', () {
    expect(isUsablePhoto(_jpeg), isTrue);
    expect(isUsablePhoto(Uint8List.fromList('RIFF1234WEBPVP8 '.codeUnits)), isTrue);
    expect(isUsablePhoto(Uint8List.fromList('<html></html>'.codeUnits)), isFalse);
    expect(isUsablePhoto(Uint8List(0)), isFalse);
    expect(isUsablePhoto(Uint8List(6 * 1024 * 1024)..setAll(0, _jpeg)), isFalse);
  });
}
