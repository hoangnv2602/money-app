import 'dart:async';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/errors/app_exception.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/finance/finance_local_datasource.dart';
import 'package:money_app/core/finance/finance_service.dart';
import 'package:money_app/core/sync/dao/sync_dao.dart';
import 'package:money_app/core/sync/sync_api.dart';
import 'package:money_app/core/sync/sync_engine.dart';
import 'package:money_app/core/utils/money.dart';
import 'package:money_app/features/transaction/data/datasources/transaction_local_datasource.dart';
import 'package:money_app/features/transaction/data/datasources/transaction_remote_datasource.dart';
import 'package:money_app/features/transaction/data/repositories/transaction_repository_impl.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';
import 'package:money_app/features/transaction/domain/entities/transaction_totals.dart';
import 'package:money_app/features/transaction/domain/repositories/transaction_repository.dart';
import 'package:money_app/features/transaction/presentation/cubit/transaction_cubit.dart';
import 'package:money_app/features/wallet/data/datasources/wallet_local_datasource.dart';
import 'package:money_app/features/wallet/data/datasources/wallet_remote_datasource.dart';
import 'package:money_app/features/wallet/data/repositories/wallet_repository_impl.dart';
import 'package:money_app/features/wallet/domain/entities/wallet.dart';
import 'package:money_app/features/transaction/domain/requests/create_transaction_request.dart';
import 'package:money_app/features/transaction/domain/requests/create_transfer_request.dart';
import 'package:money_app/features/transaction/domain/requests/update_transaction_request.dart';
import 'package:money_app/features/wallet/domain/requests/update_wallet_request.dart';
import 'package:money_app/features/wallet/domain/requests/create_wallet_request.dart';

/// Server giả: đếm lời gọi, và bật/tắt được để giả lập mất mạng.
class _FakeServer implements SyncApi {
  @override
  Future<void> uploadPhoto(String transactionId, String photoId, Uint8List bytes) =>
      throw UnimplementedError();
  @override
  Future<Uint8List> downloadPhoto(String transactionId, String photoId) =>
      throw UnimplementedError();

  bool online = false;
  int attempts = 0;

  final List<String> received = [];
  final List<SyncChanges> queued = [];

  @override
  Future<SyncChanges> getChanges(DateTime? since) async {
    if (!online) throw Exception('Không có mạng');

    received.add('GET /sync/changes?since=$since');

    return queued.isEmpty
        ? SyncChanges(serverTime: DateTime.utc(2026, 8, 16, 12))
        : queued.removeAt(0);
  }

  @override
  Future<void> push(String method, String path, Map<String, dynamic>? payload) async {
    attempts++;
    if (!online) throw const AppException('Không có mạng', isOffline: true);
    received.add('$method $path');
  }
}

/// Remote datasource của giao dịch: luôn hỏng, để chắc chắn đường ghi không đi qua nó.
class _NeverRemote implements TransactionRemoteDataSource {
  @override
  Future<List<Transaction>> getTransactions({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int pageSize = 50,
  }) async =>
      throw Exception('Không có mạng');
  @override
  Future<TransactionTotals> getTotals({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
  }) async =>
      throw Exception('Không có mạng');
  @override
  Future<Transaction> getTransaction(String id) async => throw Exception('Không có mạng');
  @override
  Future<Transaction> createTransaction(CreateTransactionRequest request) async =>
      throw Exception('Không có mạng');
  @override
  Future<List<Transaction>> createTransfer(CreateTransferRequest request) async =>
      throw Exception('Không có mạng');
  @override
  Future<Transaction> updateTransaction(String id, UpdateTransactionRequest request) async =>
      throw Exception('Không có mạng');
  @override
  Future<void> deleteTransaction(String id) async => throw Exception('Không có mạng');
}

void main() {
  late AppDatabase db;
  late SyncDao dao;
  late _FakeServer server;
  late SyncEngine engine;
  late TransactionRepositoryImpl repository;
  late FinanceService finance;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = SyncDao(db);
    server = _FakeServer();
    engine = SyncEngine(db, dao, server);
    finance = FinanceService(FinanceLocalDataSourceImpl(db), db);

    repository = TransactionRepositoryImpl(
      remoteDataSource: _NeverRemote(),
      localDataSource: TransactionLocalDataSourceImpl(db),
      financeService: finance,
      outbox: dao,
    );

    await db.into(db.walletsTable).insert(WalletsTableCompanion.insert(
          walletId: 'w-1',
          name: 'Ví chính',
          initialBalance: Value(Money.toStorage(1000000)),
        ));
  });

  tearDown(() => db.close());

  Future<Transaction> createOffline({String note = 'Ăn trưa', double amount = 50000}) {
    return repository.createTransaction(CreateTransactionRequest(
      walletId: 'w-1',
      categoryId: 'c-1',
      description: note,
      amount: amount,
      transactionType: 2,
      transactionDate: DateTime.utc(2026, 8, 16, 11),
    ));
  }

  test('mất mạng vẫn tạo được giao dịch, và thấy ngay', () async {
    final created = await createOffline();

    expect(created.id, isNotEmpty, reason: 'id sinh tại máy');

    final rows = await db.select(db.transactionsTable).get();
    expect(rows, hasLength(1));
    expect(rows.single.isSynced, isFalse, reason: 'đánh dấu là chưa đẩy lên được');
  });

  test('số dư đổi ngay dù server chưa biết gì', () async {
    await createOffline(amount: 50000);

    expect(await finance.walletBalance('w-1'), 950000);
  });

  test('thao tác nằm trong hàng đợi chờ gửi', () async {
    final created = await createOffline();

    final pending = await dao.getPendingItems();
    expect(pending, hasLength(1));
    expect(pending.single.entityType, 'transaction');
    expect(pending.single.entityId, created.id);
    expect(pending.single.actionType, SyncActionType.create);
  });

  test('có mạng lại thì hàng đợi được gửi đi và bản ghi thành đã đồng bộ', () async {
    await createOffline();
    server.online = true;

    final outcome = await engine.syncNow();

    expect(outcome.ok, isTrue);
    expect(outcome.pushed, 1);
    expect(server.received, contains('POST /transactions'));
    expect(await dao.getPendingCount(), 0);

    final row = await db.select(db.transactionsTable).getSingle();
    expect(row.isSynced, isTrue);
  });

  test('tạo rồi xoá lúc offline thì gửi đúng hai thao tác, đúng thứ tự', () async {
    final created = await createOffline();
    await repository.deleteTransaction(created.id);

    server.online = true;
    await engine.pushPending();

    expect(server.received, [
      'POST /transactions',
      'DELETE /transactions/${created.id}',
    ]);
  });

  test('mất mạng lâu cũng không bỏ qua thao tác đầu hàng', () async {
    final created = await createOffline();
    await repository.deleteTransaction(created.id);

    for (var i = 0; i < 8; i++) {
      await engine.syncNow();
    }
    // Mỗi lượt chỉ thử đúng thao tác đầu: thử cả cái sau là nó có thể lên server trước.
    expect(server.attempts, 8);

    server.online = true;
    await engine.pushPending();

    expect(server.received, [
      'POST /transactions',
      'DELETE /transactions/${created.id}',
    ]);
  });

  test('mạng hỏng giữa chừng thì dừng lại, giữ nguyên hàng đợi cho lần sau', () async {
    await createOffline(note: 'Khoản 1');
    await createOffline(note: 'Khoản 2');
    final outcome = await engine.syncNow();

    expect(outcome.ok, isFalse, reason: 'kéo về cũng hỏng nên cả lượt coi như hỏng');
    expect(await dao.getPendingCount(), 2, reason: 'không được vứt thao tác nào');
  });

  test('kéo về áp dữ liệu server và ghi nhớ con trỏ', () async {
    server.online = true;
    server.queued.add(SyncChanges(
      serverTime: DateTime.utc(2026, 8, 16, 12),
      transactions: [
        SyncItem(
          id: 'tx-server',
          isDeleted: false,
          updatedAt: DateTime.utc(2026, 8, 16, 11),
          data: {
            'walletId': 'w-1',
            'categoryId': null,
            'description': 'Từ máy khác',
            'amount': 70000,
            'transactionType': 2,
            'transactionDate': '2026-08-16T10:00:00Z',
            'createdAt': '2026-08-16T10:00:00Z',
          },
        ),
      ],
    ));

    final applied = await engine.pull();

    expect(applied, 1);
    expect(await engine.cursor, DateTime.utc(2026, 8, 16, 12));

    final row = await db.select(db.transactionsTable).getSingle();
    expect(row.description, 'Từ máy khác');
    expect(Money.fromStorage(row.amount), 70000);
  });

  test('bia mộ từ server thì xoá bản ghi tại máy', () async {
    server.online = true;
    await db.into(db.transactionsTable).insert(TransactionsTableCompanion.insert(
          transactionId: 'tx-cu',
          walletId: 'w-1',
          description: 'Sẽ bị xoá ở máy khác',
          amount: Money.toStorage(10000),
          transactionType: 2,
          transactionDate: DateTime.utc(2026, 8, 15),
        ));

    server.queued.add(SyncChanges(
      serverTime: DateTime.utc(2026, 8, 16, 12),
      transactions: [
        SyncItem(
          id: 'tx-cu',
          isDeleted: true,
          updatedAt: DateTime.utc(2026, 8, 16, 11),
        ),
      ],
    ));

    await engine.pull();

    expect(await db.select(db.transactionsTable).get(), isEmpty);
  });

  /// Đây là chỗ dễ mất dữ liệu người dùng nhất trong cả luồng đồng bộ.
  test('bản server không đè lên thay đổi tại máy chưa kịp gửi', () async {
    final mine = await createOffline(note: 'Bản của tôi');
    server.online = true;

    server.queued.add(SyncChanges(
      serverTime: DateTime.utc(2026, 8, 16, 12),
      transactions: [
        SyncItem(
          id: mine.id,
          isDeleted: false,
          updatedAt: DateTime.utc(2026, 8, 16, 11),
          data: {
            'walletId': 'w-1',
            'categoryId': null,
            'description': 'Bản cũ của server',
            'amount': 1,
            'transactionType': 2,
            'transactionDate': '2026-08-16T10:00:00Z',
            'createdAt': '2026-08-16T10:00:00Z',
          },
        ),
      ],
    ));

    await engine.pull();

    final row = await db.select(db.transactionsTable).getSingle();
    expect(row.description, 'Bản của tôi',
        reason: 'thay đổi chưa gửi đi không được bản server ghi đè');
  });

  test('gửi lại nhiều lần một thao tác không nhân bản hàng đợi', () async {
    final created = await createOffline();
    await repository.deleteTransaction(created.id);
    await repository.deleteTransaction(created.id);

    final pending = await dao.getPendingItems();
    final deletes = pending.where((p) => p.actionType == SyncActionType.delete);

    expect(deletes, hasLength(1));
  });

  test('ví tạo lúc offline cũng nằm trong hàng đợi và gửi lên đúng chỗ', () async {
    final walletRepo = WalletRepositoryImpl(
      remoteDataSource: _NeverWalletRemote(),
      localDataSource: WalletLocalDataSourceImpl(db),
      financeService: finance,
      outbox: dao,
    );

    final created = await walletRepo.createWallet(CreateWalletRequest(
      name: 'Ví mới',
      currency: 'VND',
      walletType: 1,
      initialBalance: 200000.0,
    ));

    final rows = await (db.select(db.walletsTable)
          ..where((t) => t.walletId.equals(created.id)))
        .getSingle();
    expect(rows.isSynced, isFalse);

    server.online = true;
    await engine.pushPending();

    expect(server.received, contains('POST /wallets'));
  });

  /// Đọc phải là đọc thuần. Còn gọi mạng trong lúc đọc thì bật watchChanges lên là
  /// vòng lặp vô tận: đọc -> làm mới -> ghi -> báo đổi -> đọc lại.
  test('đọc dữ liệu không gọi mạng, kể cả khi đang có mạng', () async {
    await createOffline();
    server.online = true;

    final before = server.received.length;

    await repository.getTransactions();
    await repository.getTotals();

    expect(server.received.length, before);
  });

  test('cubit nghe tín hiệu đổi dữ liệu mà không tự kích hoạt lại chính nó', () async {
    // Phải có sẵn dữ liệu, không thì lượt nạp đầu ném lỗi và cubit ở trạng thái lỗi —
    // lúc đó tín hiệu bị bỏ qua, đúng như thiết kế.
    await createOffline();

    var reads = 0;
    final signal = StreamController<void>.broadcast();
    addTearDown(signal.close);

    final cubit = TransactionCubit(
      _CountingRepository(repository, () => reads++),
      localChanges: signal.stream,
    );
    addTearDown(cubit.close);

    await cubit.loadTransactions();
    final afterFirstLoad = reads;

    signal.add(null);
    // Cubit gom tín hiệu trong 400ms rồi mới nạp.
    await Future<void>.delayed(const Duration(milliseconds: 600));

    expect(reads, greaterThan(afterFirstLoad), reason: 'có tín hiệu thì phải nạp lại');
    expect(reads, lessThan(afterFirstLoad + 5),
        reason: 'nạp lại một lần rồi dừng, không tự gọi mình mãi');
  });
}

/// Đếm số lượt đọc để bắt vòng lặp nếu có.
class _CountingRepository implements TransactionRepository {
  final TransactionRepository _inner;
  final void Function() _onRead;

  _CountingRepository(this._inner, this._onRead);

  @override
  Future<List<Transaction>> getTransactions({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int pageSize = 50,
    bool forceRefresh = false,
  }) {
    _onRead();
    return _inner.getTransactions(
      walletId: walletId,
      startDate: startDate,
      endDate: endDate,
      page: page,
      pageSize: pageSize,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<TransactionTotals> getTotals({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
  }) =>
      _inner.getTotals(walletId: walletId, startDate: startDate, endDate: endDate);

  @override
  Future<Transaction> getTransaction(String id) => _inner.getTransaction(id);
  @override
  Future<Transaction> createTransaction(CreateTransactionRequest request) =>
      _inner.createTransaction(request);
  @override
  Future<void> createTransfer(CreateTransferRequest request) => _inner.createTransfer(request);
  @override
  Future<Transaction> updateTransaction(String id, UpdateTransactionRequest request) =>
      _inner.updateTransaction(id, request);
  @override
  Future<void> deleteTransaction(String id) => _inner.deleteTransaction(id);
}

class _NeverWalletRemote implements WalletRemoteDataSource {
  @override
  Future<List<Wallet>> getWallets() async => throw Exception('Không có mạng');
  @override
  Future<Wallet> getWallet(String id) async => throw Exception('Không có mạng');
  @override
  Future<Wallet> createWallet(CreateWalletRequest request) async =>
      throw Exception('Không có mạng');
  @override
  Future<Wallet> updateWallet(String id, UpdateWalletRequest request) async =>
      throw Exception('Không có mạng');
  @override
  Future<void> deleteWallet(String id) async => throw Exception('Không có mạng');
}
