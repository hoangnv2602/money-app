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
import 'package:money_app/features/transaction/domain/repositories/transaction_repository.dart';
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
    // Cubit gom tín hiệu đổi dữ liệu trong 400ms rồi mới nạp một lượt.
    await Future<void>.delayed(const Duration(milliseconds: 600));

    expect((listCubit.state as TransactionLoaded).transactions, hasLength(1),
        reason: 'sổ giao dịch phải tự hiện giao dịch mới');
  });

  test('sửa ngày sang tháng khác thì kỳ đang xem không còn giao dịch đó', () async {
    final local = TransactionLocalDataSourceImpl(db);
    final repository = TransactionRepositoryImpl(
      remoteDataSource: _EmptyRemote(),
      localDataSource: local,
      financeService: FinanceService(FinanceLocalDataSourceImpl(db), db),
      outbox: SyncDao(db),
    );

    final listCubit = TransactionCubit(repository);
    addTearDown(listCubit.close);

    final now = DateTime.now();
    final created = await repository.createTransaction({
      'walletId': 'w-1',
      'categoryId': 'c-1',
      'description': 'Đổi ngày',
      'amount': 50000.0,
      'transactionType': 2,
      'transactionDate': now,
    });

    // Sổ giao dịch đang xem kỳ "Tháng này".
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month, now.day, 23, 59, 59);

    await listCubit.loadTransactions(start: start, end: end);
    expect((listCubit.state as TransactionLoaded).transactions, hasLength(1));

    // Dời sang tháng trước.
    await repository.updateTransaction(created.id, {
      'walletId': 'w-1',
      'categoryId': 'c-1',
      'description': 'Đổi ngày',
      'amount': 50000.0,
      'transactionType': 2,
      'transactionDate': DateTime(now.year, now.month - 1, 15),
    });

    await listCubit.reloadNow();

    expect((listCubit.state as TransactionLoaded).transactions, isEmpty,
        reason: 'giao dịch đã dời sang tháng khác, kỳ này không được giữ lại');
  });

  /// Ghi xong là dữ liệu trong máy đã đủ để hiển thị. Chờ thêm một lượt gọi mạng nữa
  /// mới đóng form là bắt người dùng đứng nhìn nút Lưu quay, và mạng càng chậm thì
  /// càng lâu — trong khi kết quả hiện ra y hệt.
  test('bấm Lưu không chờ mạng', () async {
    final slow = _SlowRemote(const Duration(seconds: 2));

    final cubit = TransactionCubit(TransactionRepositoryImpl(
      remoteDataSource: slow,
      localDataSource: TransactionLocalDataSourceImpl(db),
      financeService: FinanceService(FinanceLocalDataSourceImpl(db), db),
      outbox: SyncDao(db),
    ));
    addTearDown(cubit.close);

    final watch = Stopwatch()..start();
    await cubit.addTransaction(sheetPayload());
    watch.stop();

    expect(watch.elapsed, lessThan(const Duration(milliseconds: 500)),
        reason: 'mạng chậm 2 giây mà nút Lưu vẫn phải trả về ngay');
    expect((cubit.state as TransactionLoaded).transactions, hasLength(1));
  });

  /// Kỳ kề bên đã được nạp trước nên giữ sẵn nội dung cũ. Sửa ngày đẩy giao dịch sang
  /// đúng kỳ đó mà không làm mới thì vuốt sang là thấy danh sách thiếu.
  test('sửa ngày xong thì kỳ kề bên cũng phải được làm mới', () async {
    final local = TransactionLocalDataSourceImpl(db);
    final repository = TransactionRepositoryImpl(
      remoteDataSource: _EmptyRemote(),
      localDataSource: local,
      financeService: FinanceService(FinanceLocalDataSourceImpl(db), db),
      outbox: SyncDao(db),
    );

    final cubit = TransactionCubit(repository);
    addTearDown(cubit.close);

    final now = DateTime.now();
    final thisMonthStart = DateTime(now.year, now.month, 1);
    final thisMonthEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);
    final lastMonthStart = DateTime(now.year, now.month - 1, 1);
    final lastMonthEnd = DateTime(now.year, now.month, 1)
        .subtract(const Duration(seconds: 1));

    final created = await repository.createTransaction({
      'walletId': 'w-1',
      'categoryId': 'c-1',
      'description': 'Sẽ dời sang tháng trước',
      'amount': 50000.0,
      'transactionType': 2,
      'transactionDate': now,
    });

    // Người dùng đang ở "Tháng này"; kỳ "Tháng trước" đã được nạp trước và đang rỗng.
    await cubit.loadTransactions(start: thisMonthStart, end: thisMonthEnd);
    await cubit.prefetch(start: lastMonthStart, end: lastMonthEnd);

    await repository.updateTransaction(created.id, {
      'walletId': 'w-1',
      'categoryId': 'c-1',
      'description': 'Sẽ dời sang tháng trước',
      'amount': 50000.0,
      'transactionType': 2,
      'transactionDate': DateTime(now.year, now.month - 1, 15),
    });

    await cubit.reloadNow();
    await cubit.prefetch(start: lastMonthStart, end: lastMonthEnd);

    // Vuốt sang tháng trước.
    await cubit.loadTransactions(start: lastMonthStart, end: lastMonthEnd);

    expect((cubit.state as TransactionLoaded).transactions, hasLength(1),
        reason: 'kỳ kề bên phải thấy giao dịch vừa dời sang');
  });

  /// Màn chi tiết xoá giao dịch qua repository, tức là **ngoài** cubit của sổ giao
  /// dịch. Cache trong cubit vẫn còn "tươi" nên một lượt nạp thường sẽ trả lại y nguyên
  /// danh sách cũ — dòng vừa xoá vẫn nằm đó.
  test('xoá ở nơi khác rồi reloadNow thì danh sách hết dòng đó', () async {
    final local = TransactionLocalDataSourceImpl(db);
    final repository = TransactionRepositoryImpl(
      remoteDataSource: _EmptyRemote(),
      localDataSource: local,
      financeService: FinanceService(FinanceLocalDataSourceImpl(db), db),
      outbox: SyncDao(db),
    );

    final listCubit = TransactionCubit(repository);
    addTearDown(listCubit.close);

    final created = await repository.createTransaction({
      'walletId': 'w-1',
      'categoryId': 'c-1',
      'description': 'Sẽ bị xoá',
      'amount': 50000.0,
      'transactionType': 2,
      'transactionDate': DateTime.now(),
    });

    await listCubit.loadTransactions();
    expect((listCubit.state as TransactionLoaded).transactions, hasLength(1));

    // Xoá bằng repository, không qua cubit — đúng như màn chi tiết đang làm.
    await repository.deleteTransaction(created.id);

    // Nạp lại kiểu thường: cache còn tươi nên trả lại đúng danh sách cũ.
    await listCubit.loadTransactions();
    expect((listCubit.state as TransactionLoaded).transactions, hasLength(1),
        reason: 'đây chính là lý do phải có reloadNow');

    await listCubit.reloadNow();
    expect((listCubit.state as TransactionLoaded).transactions, isEmpty);
  });

  /// Nạp lại sau một thao tác không được bật màn hình chờ: chớp trắng rồi hiện lại gần
  /// như y nguyên là cảm giác giật.
  test('nạp lại sau thay đổi không nháy màn hình chờ', () async {
    await cubit.addTransaction(sheetPayload());

    final seen = <TransactionState>[];
    final sub = cubit.stream.listen(seen.add);
    addTearDown(sub.cancel);

    await cubit.reloadNow();
    await Future<void>.delayed(Duration.zero);

    expect(seen.whereType<TransactionLoading>(), isEmpty);
  });

  /// Một thao tác xoá sinh ra nhiều lượt ghi xuống SQLite (xoá bản ghi, xếp hàng đợi,
  /// đánh dấu đã đồng bộ). Nạp lại theo từng lượt thì màn hình chớp mấy lần liền.
  test('nhiều lượt ghi dồn dập chỉ gây một lượt nạp lại', () async {
    final finance = FinanceService(FinanceLocalDataSourceImpl(db), db);
    var reads = 0;

    final listCubit = TransactionCubit(
      _CountingRepository(
        TransactionRepositoryImpl(
          remoteDataSource: _EmptyRemote(),
          localDataSource: TransactionLocalDataSourceImpl(db),
          financeService: finance,
          outbox: SyncDao(db),
        ),
        () => reads++,
      ),
      localChanges: finance.watchChanges(),
    );
    addTearDown(listCubit.close);

    await listCubit.loadTransactions();
    final before = reads;

    // Năm lượt ghi cách nhau một nhịp, đúng kiểu một thao tác xoá kèm đồng bộ gây ra:
    // xoá bản ghi -> xếp hàng đợi -> gửi lên -> đánh dấu đã đồng bộ. Ghi liền tay thì
    // Drift tự gộp thành một sự kiện và không tái hiện được vấn đề.
    final local = TransactionLocalDataSourceImpl(db);
    for (var i = 0; i < 5; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 40));
      await local.saveTransaction(Transaction(
        id: 'tx-burst-$i',
        walletId: 'w-1',
        description: 'Ghi liên tiếp $i',
        amount: 1000,
        type: TransactionType.expense,
        transactionDate: DateTime(2026, 8, 16),
        createdAt: DateTime(2026, 8, 16),
      ));
    }

    await Future<void>.delayed(const Duration(milliseconds: 700));

    expect(reads - before, 1,
        reason: 'gom lại thành đúng một lượt nạp, không phải năm');
  });
}

/// Đếm số lượt đọc để bắt việc nạp lại thừa.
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
  Future<Transaction> createTransaction(Map<String, dynamic> data) =>
      _inner.createTransaction(data);
  @override
  Future<void> createTransfer(Map<String, dynamic> data) => _inner.createTransfer(data);
  @override
  Future<Transaction> updateTransaction(String id, Map<String, dynamic> data) =>
      _inner.updateTransaction(id, data);
  @override
  Future<void> deleteTransaction(String id) => _inner.deleteTransaction(id);
}

/// Mạng chạy được nhưng chậm, để đo xem nút Lưu có chờ nó không.
class _SlowRemote implements TransactionRemoteDataSource {
  final Duration delay;

  _SlowRemote(this.delay);

  @override
  Future<List<Transaction>> getTransactions({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int pageSize = 50,
  }) async {
    await Future<void>.delayed(delay);
    return const [];
  }

  @override
  Future<TransactionTotals> getTotals({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    await Future<void>.delayed(delay);
    return const TransactionTotals();
  }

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
