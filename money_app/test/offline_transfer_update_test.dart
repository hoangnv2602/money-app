import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/errors/app_exception.dart';
import 'package:money_app/core/finance/finance_local_datasource.dart';
import 'package:money_app/core/finance/finance_service.dart';
import 'package:money_app/core/sync/dao/sync_dao.dart';
import 'package:money_app/core/sync/sync_api.dart';
import 'package:money_app/core/sync/sync_engine.dart';
import 'package:money_app/core/utils/money.dart';
import 'package:money_app/features/budget/data/datasources/budget_local_datasource.dart';
import 'package:money_app/features/budget/data/datasources/budget_remote_datasource.dart';
import 'package:money_app/features/budget/data/repositories/budget_repository_impl.dart';
import 'package:money_app/features/budget/domain/requests/update_budget_request.dart';
import 'package:money_app/features/transaction/data/datasources/transaction_local_datasource.dart';
import 'package:money_app/features/transaction/data/datasources/transaction_remote_datasource.dart';
import 'package:money_app/features/transaction/data/repositories/transaction_repository_impl.dart';
import 'package:money_app/features/transaction/domain/requests/create_transfer_request.dart';
import 'package:money_app/features/transaction/domain/requests/update_transaction_request.dart';
import 'package:money_app/features/wallet/data/datasources/wallet_local_datasource.dart';
import 'package:money_app/features/wallet/data/datasources/wallet_remote_datasource.dart';
import 'package:money_app/features/wallet/data/repositories/wallet_repository_impl.dart';
import 'package:money_app/features/wallet/domain/requests/update_wallet_request.dart';

/// Gọi thẳng server lúc nào cũng hỏng theo [error].
class _Remote
    implements TransactionRemoteDataSource, WalletRemoteDataSource, BudgetRemoteDataSource {
  AppException error = const AppException('Không có mạng', isOffline: true);

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<Never>.error(error);
}

class _Server implements SyncApi {
  @override
  Future<void> uploadPhoto(String transactionId, String photoId, Uint8List bytes) =>
      throw UnimplementedError();
  @override
  Future<Uint8List> downloadPhoto(String transactionId, String photoId) =>
      throw UnimplementedError();

  AppException? error = const AppException('Không có mạng', isOffline: true);
  final List<(String, Map<String, dynamic>?)> received = [];

  @override
  Future<SyncChanges> getChanges(DateTime? since) async =>
      SyncChanges(serverTime: DateTime.utc(2026, 8, 16, 12));

  @override
  Future<void> push(String method, String path, Map<String, dynamic>? payload) async {
    if (error case final e?) throw e;
    received.add(('$method $path', payload));
  }
}

void main() {
  late AppDatabase db;
  late SyncDao dao;
  late _Server server;
  late SyncEngine engine;
  late FinanceService finance;
  late _Remote remote;
  late TransactionRepositoryImpl transactions;
  late WalletRepositoryImpl wallets;
  late BudgetRepositoryImpl budgets;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = SyncDao(db);
    server = _Server();
    engine = SyncEngine(db, dao, server);
    finance = FinanceService(FinanceLocalDataSourceImpl(db), db);
    remote = _Remote();
    transactions = TransactionRepositoryImpl(
      remoteDataSource: remote,
      localDataSource: TransactionLocalDataSourceImpl(db),
      financeService: finance,
      outbox: dao,
      onQueued: engine.pushPending,
    );
    wallets = WalletRepositoryImpl(
      remoteDataSource: remote,
      localDataSource: WalletLocalDataSourceImpl(db),
      financeService: finance,
      outbox: dao,
      onQueued: engine.pushPending,
    );
    budgets = BudgetRepositoryImpl(
      remote,
      BudgetLocalDataSourceImpl(db),
      finance,
      dao,
      onQueued: engine.pushPending,
    );

    for (final id in ['w-1', 'w-2']) {
      await db.into(db.walletsTable).insert(WalletsTableCompanion.insert(
            walletId: id,
            name: id,
            note: const Value('ghi chú cũ'),
            initialBalance: Value(Money.toStorage(1000000)),
            targetAmount: Value(Money.toStorage(5000000)),
            targetDate: Value(DateTime.utc(2027)),
          ));
    }
    await db.into(db.budgetsTable).insert(BudgetsTableCompanion.insert(
          budgetId: 'b-1',
          name: 'Ăn uống',
          amount: Money.toStorage(2000000),
          startDate: DateTime(2026, 8),
          endDate: DateTime(2026, 8, 31),
        ));
  });

  tearDown(() => db.close());

  CreateTransferRequest transfer({double? received}) => CreateTransferRequest(
        fromWalletId: 'w-1',
        toWalletId: 'w-2',
        amount: 300000,
        receivedAmount: received,
        transactionDate: DateTime.utc(2026, 8, 16),
      );

  Future<List<int>> balances() async {
    final all = await finance.allWalletBalances();
    return [all['w-1']!.toInt(), all['w-2']!.toInt()];
  }

  test('chuyển tiền lúc mất mạng: hai số dư đổi ngay, có mạng thì gửi đúng một lần', () async {
    await transactions.createTransfer(transfer(received: 290000));

    expect(await balances(), [700000, 1290000]);
    final totals = await transactions.getTotals();
    expect((totals.income, totals.expense), (0, 0), reason: 'chuyển ví không phải thu chi');

    server.error = null;
    await engine.pushPending();
    await engine.pushPending();

    final (path, payload) = server.received.single;
    expect(path, 'POST /transactions/transfer');

    final legs = await db.select(db.transactionsTable).get();
    expect({for (final l in legs) l.transactionId}, {payload!['outgoingId'], payload['incomingId']});
    expect(legs.map((l) => l.transferGroupId).toSet(), {payload['outgoingId']});
    expect(legs.every((l) => l.isSynced), isTrue);
  });

  test('server từ chối chuyển tiền thì báo ngay, không trừ tiền', () async {
    remote.error = const AppException('Hai ví khác loại tiền', statusCode: 400);

    await expectLater(transactions.createTransfer(transfer()), throwsA(isA<AppException>()));

    expect(await balances(), [1000000, 1000000]);
    expect(await dao.getPendingCount(), 0);
  });

  test('xoá một vế chuyển tiền lúc mất mạng thì cả hai ví về số cũ', () async {
    await transactions.createTransfer(transfer());
    final leg = (await db.select(db.transactionsTable).get()).last;

    await transactions.deleteTransaction(leg.transactionId);
    expect(await balances(), [1000000, 1000000]);

    server.error = null;
    await engine.pushPending();
    expect(server.received.map((r) => r.$1),
        ['POST /transactions/transfer', 'DELETE /transactions/${leg.transactionId}']);
  });

  test('xoá trắng ghi chú giao dịch thì server cũng xoá; không nhắc tới thì giữ nguyên', () async {
    for (final id in ['t-1', 't-2']) {
      await db.into(db.transactionsTable).insert(TransactionsTableCompanion.insert(
            transactionId: id,
            walletId: 'w-1',
            description: 'Ăn uống',
            amount: Money.toStorage(50000),
            transactionType: 2,
            transactionDate: DateTime.utc(2026, 8, 16),
            note: const Value('ghi chú cũ'),
          ));
    }

    final cleared =
        await transactions.updateTransaction('t-1', const UpdateTransactionRequest(note: ''));
    final kept =
        await transactions.updateTransaction('t-2', const UpdateTransactionRequest(amount: 60000));
    expect((cleared.note, kept.note), (null, 'ghi chú cũ'));

    server.error = null;
    await engine.pushPending();
    expect({for (final r in server.received) r.$1: r.$2!['note']},
        {'PUT /transactions/t-1': '', 'PUT /transactions/t-2': 'ghi chú cũ'});
  });

  test('sửa ví lúc mất mạng hai lần: hiện ngay, gửi gộp, trường không sửa giữ nguyên', () async {
    await wallets.updateWallet('w-1', const UpdateWalletRequest(name: 'Tên mới', targetAmount: 0));
    final updated = await wallets.updateWallet(
      'w-1',
      UpdateWalletRequest(initialBalance: 1500000, targetDate: UpdateWalletRequest.clearTargetDate),
    );

    expect((updated.name, updated.balance, updated.note), ('Tên mới', 1500000, 'ghi chú cũ'));
    expect((updated.targetAmount, updated.targetDate), (null, null));

    server.error = null;
    await engine.pushPending();
    final (path, payload) = server.received.single;
    expect(path, 'PUT /wallets/w-1');
    expect(payload!.keys, unorderedEquals(['name', 'targetAmount', 'initialBalance', 'targetDate']));
  });

  test('sửa ngân sách lúc mất mạng: hiện ngay, có mạng thì gửi', () async {
    final updated =
        await budgets.updateBudget('b-1', const UpdateBudgetRequest(amount: 3000000));
    expect((updated.amount, updated.name), (3000000, 'Ăn uống'));
    expect((await budgets.getBudgets()).single.amount, 3000000);

    server.error = null;
    await engine.pushPending();
    expect(server.received.single.$1, 'PUT /budgets/b-1');
    expect((await db.select(db.budgetsTable).get()).single.isSynced, isTrue);
  });

  test('bản sửa gửi sau bị từ chối thì không kẹt hàng đợi, và tải lại bản của server', () async {
    await budgets.updateBudget('b-1', const UpdateBudgetRequest(amount: 3000000));
    await wallets.updateWallet('w-1', const UpdateWalletRequest(name: 'Tên mới'));

    server.error = const AppException('Không hợp lệ', statusCode: 400);
    await engine.pushPending();

    expect(await dao.getPendingCount(), 0);
    expect(await engine.cursor, isNull, reason: 'kéo lại từ đầu mới có bản cũ của server');
    expect((await db.select(db.budgetsTable).get()).single.isSynced, isTrue);
  });

  test('máy khác đã xoá ví và ngân sách thì máy này cũng bỏ', () async {
    await budgets.updateBudget('b-1', const UpdateBudgetRequest(amount: 3000000));
    await wallets.updateWallet('w-1', const UpdateWalletRequest(name: 'Tên mới'));

    server.error = const AppException('Không tìm thấy', statusCode: 404);
    await engine.pushPending();

    expect(await db.select(db.budgetsTable).get(), isEmpty);
    expect((await db.select(db.walletsTable).get()).map((w) => w.walletId), ['w-2']);
    expect(await dao.getPendingCount(), 0);
  });
}
