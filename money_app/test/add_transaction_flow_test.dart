import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/finance/finance_local_datasource.dart';
import 'package:money_app/core/finance/finance_service.dart';
import 'package:money_app/core/sync/dao/sync_dao.dart';
import 'package:money_app/core/utils/money.dart';
import 'package:money_app/features/transaction/data/datasources/transaction_local_datasource.dart';
import 'package:money_app/features/transaction/data/datasources/transaction_remote_datasource.dart';
import 'package:money_app/features/transaction/data/repositories/transaction_repository_impl.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';
import 'package:money_app/features/transaction/domain/entities/transaction_totals.dart';
import 'package:money_app/features/transaction/presentation/cubit/transaction_cubit.dart';

/// Server có thật và trả về danh sách rỗng — đúng tình huống người dùng vừa cài app,
/// hoặc kỳ đang xem chưa có giao dịch nào trên server.
class _EmptyRemote implements TransactionRemoteDataSource {
  @override
  Future<List<Transaction>> getTransactions({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int pageSize = 50,
  }) async =>
      const [];

  @override
  Future<TransactionTotals> getTotals({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
  }) async =>
      const TransactionTotals();

  @override
  Future<Transaction> getTransaction(String id) async => throw UnimplementedError();
  @override
  Future<Transaction> createTransaction({
    required String walletId,
    required String categoryId,
    required String description,
    required double amount,
    required int transactionType,
    required DateTime transactionDate,
    String? note,
  }) async =>
      throw UnimplementedError();
  @override
  Future<void> createTransfer({
    required String fromWalletId,
    required String toWalletId,
    required double amount,
    double? receivedAmount,
    required DateTime transactionDate,
    String? description,
    String? note,
  }) async =>
      throw UnimplementedError();
  @override
  Future<Transaction> updateTransaction(String id, Map<String, dynamic> data) async =>
      throw UnimplementedError();
  @override
  Future<void> deleteTransaction(String id) async {}
}

/// Đúng đường đi khi bấm Lưu ở sheet thêm giao dịch.
void main() {
  late AppDatabase db;
  late TransactionCubit cubit;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());

    await db.into(db.walletsTable).insert(WalletsTableCompanion.insert(
          walletId: 'w-1',
          name: 'Tiền mặt',
          initialBalance: Value(Money.toStorage(1000000)),
        ));

    final finance = FinanceService(FinanceLocalDataSourceImpl(db), db);

    cubit = TransactionCubit(
      TransactionRepositoryImpl(
        remoteDataSource: _EmptyRemote(),
        localDataSource: TransactionLocalDataSourceImpl(db),
        financeService: finance,
        outbox: SyncDao(db),
      ),
      // Đúng như DI thật: cubit nghe tín hiệu đổi dữ liệu, nên ghi vào SQLite sẽ kích
      // hoạt một lượt nạp chạy song song với lượt nạp của chính addTransaction.
      localChanges: finance.watchChanges(),
    );
  });

  tearDown(() async {
    await cubit.close();
    await db.close();
  });

  /// Payload dựng y hệt add_transaction_page.dart.
  Map<String, dynamic> sheetPayload() => {
        'walletId': 'w-1',
        'categoryId': 'c-1',
        'description': 'Ăn trưa',
        'amount': 50000.0,
        'transactionType': 2,
        'transactionDate': DateTime(2026, 8, 16, 12),
        'note': null,
      };

  test('bấm Lưu không ném lỗi', () async {
    await cubit.addTransaction(sheetPayload());

    expect(cubit.state, isA<TransactionLoaded>());
  });

  test('giao dịch vừa lưu hiện ra trong danh sách', () async {
    await cubit.addTransaction(sheetPayload());

    final loaded = cubit.state as TransactionLoaded;
    expect(loaded.transactions.map((t) => t.description), contains('Ăn trưa'));
  });

  test('lưu hai giao dịch thì cả hai đều còn', () async {
    await cubit.addTransaction(sheetPayload());
    await cubit.addTransaction({...sheetPayload(), 'description': 'Cà phê'});

    final loaded = cubit.state as TransactionLoaded;
    expect(loaded.transactions, hasLength(2));
  });

  test('tổng chi cộng đúng giao dịch vừa thêm', () async {
    await cubit.addTransaction(sheetPayload());

    expect((cubit.state as TransactionLoaded).totalExpense, 50000);
  });

  /// Lỗi gốc: cubit vừa nghe tín hiệu đổi dữ liệu vừa tự nạp lại, hai lượt cùng một kỳ
  /// chạy song song. Lượt thứ hai bỏ đi tay không rồi kết luận là tải hỏng.
  test('lưu liên tiếp nhiều giao dịch không rơi vào màn hình lỗi', () async {
    for (var i = 0; i < 5; i++) {
      await cubit.addTransaction({...sheetPayload(), 'description': 'Khoản $i'});

      expect(cubit.state, isA<TransactionLoaded>(),
          reason: 'lần lưu thứ ${i + 1} đẩy màn hình sang trạng thái lỗi');
    }

    expect((cubit.state as TransactionLoaded).transactions, hasLength(5));
  });

  test('đóng cubit giữa lúc đang nạp không ném lỗi emit-sau-close', () async {
    final saving = cubit.addTransaction(sheetPayload());
    await cubit.close();
    await saving;
  });

  /// Sheet thêm giao dịch dùng một instance cubit khác với màn hình sổ giao dịch
  /// (đăng ký kiểu factory). Nên sổ giao dịch chỉ biết có giao dịch mới nhờ tín hiệu
  /// đổi dữ liệu trong máy — nếu tín hiệu không tới, người dùng phải tự tải lại.
  test('màn hình khác đang mở cũng thấy giao dịch vừa lưu, không cần tải lại', () async {
    final finance = FinanceService(FinanceLocalDataSourceImpl(db), db);

    final listCubit = TransactionCubit(
      TransactionRepositoryImpl(
        remoteDataSource: _EmptyRemote(),
        localDataSource: TransactionLocalDataSourceImpl(db),
        financeService: finance,
        outbox: SyncDao(db),
      ),
      localChanges: finance.watchChanges(),
    );
    addTearDown(listCubit.close);

    // Sổ giao dịch đang mở và đã nạp xong.
    await listCubit.loadTransactions();
    expect((listCubit.state as TransactionLoaded).transactions, isEmpty);

    // Người dùng lưu từ sheet — một cubit hoàn toàn khác.
    await cubit.addTransaction(sheetPayload());
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect((listCubit.state as TransactionLoaded).transactions, hasLength(1),
        reason: 'sổ giao dịch phải tự hiện giao dịch mới');
  });
}
