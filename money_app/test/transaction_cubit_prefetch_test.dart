import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';
import 'package:money_app/features/transaction/domain/entities/transaction_totals.dart';
import 'package:money_app/features/transaction/domain/repositories/transaction_repository.dart';
import 'package:money_app/features/transaction/presentation/cubit/transaction_cubit.dart';
import 'package:money_app/features/transaction/domain/requests/create_transaction_request.dart';
import 'package:money_app/features/transaction/domain/requests/create_transfer_request.dart';
import 'package:money_app/features/transaction/domain/requests/update_transaction_request.dart';

/// Repository giả, đếm số lần gọi theo từng kỳ để kiểm chứng việc nạp trước có thật sự
/// tiết kiệm request hay không.
class _FakeRepository implements TransactionRepository {
  final List<String> calls = [];

  String _key(DateTime? s, DateTime? e) =>
      '${s?.toIso8601String() ?? ''}..${e?.toIso8601String() ?? ''}';

  @override
  Future<List<Transaction>> getTransactions({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int pageSize = 50,
    bool forceRefresh = false,
  }) async {
    calls.add('list ${_key(startDate, endDate)} p$page');
    return [
      Transaction(
        id: 'tx-$page-${_key(startDate, endDate)}',
        walletId: 'w1',
        description: 'Giao dịch',
        amount: 1000,
        type: TransactionType.expense,
        transactionDate: startDate ?? DateTime(2026, 1, 1),
        createdAt: DateTime(2026, 1, 1),
      ),
    ];
  }

  @override
  Future<TransactionTotals> getTotals({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    calls.add('totals ${_key(startDate, endDate)}');
    return const TransactionTotals(income: 5000, expense: 1000, count: 2);
  }

  @override
  Future<Transaction> getTransaction(String id) => throw UnimplementedError();
  @override
  Future<Transaction> createTransaction(CreateTransactionRequest request) =>
      throw UnimplementedError();
  @override
  Future<List<Transaction>> createTransfer(CreateTransferRequest request) => throw UnimplementedError();
  @override
  Future<Transaction> updateTransaction(String id, UpdateTransactionRequest request) =>
      throw UnimplementedError();
  @override
  Future<void> deleteTransaction(String id) => throw UnimplementedError();
}

void main() {
  // Ba kỳ giả lập, giống cách màn hình sổ giao dịch chia tháng.
  final thisMonthStart = DateTime(2026, 8, 1);
  final thisMonthEnd = DateTime(2026, 8, 16, 10, 30);
  final lastMonthStart = DateTime(2026, 7, 1);
  final lastMonthEnd = DateTime(2026, 7, 31, 23, 59, 59);

  late _FakeRepository repo;
  late TransactionCubit cubit;

  setUp(() {
    repo = _FakeRepository();
    cubit = TransactionCubit(repo);
  });

  tearDown(() => cubit.close());

  test('kỳ đã nạp trước thì chuyển sang không gọi thêm API', () async {
    await cubit.loadTransactions(start: thisMonthStart, end: thisMonthEnd);
    await cubit.prefetch(start: lastMonthStart, end: lastMonthEnd);

    final before = repo.calls.length;

    await cubit.loadTransactions(start: lastMonthStart, end: lastMonthEnd);

    expect(repo.calls.length, before,
        reason: 'kỳ đã nằm sẵn trong cache, không được gọi lại API');
    expect(cubit.state, isA<TransactionLoaded>());
    expect((cubit.state as TransactionLoaded).start, lastMonthStart);
  });

  test('nạp trước không đè lên kỳ đang xem', () async {
    await cubit.loadTransactions(start: thisMonthStart, end: thisMonthEnd);
    await cubit.prefetch(start: lastMonthStart, end: lastMonthEnd);

    final shown = cubit.state as TransactionLoaded;
    expect(shown.start, thisMonthStart,
        reason: 'màn hình vẫn phải là kỳ người dùng đang xem');
  });

  test('nạp trước hai lần cùng một kỳ chỉ gọi API một lần', () async {
    await cubit.prefetch(start: lastMonthStart, end: lastMonthEnd);
    final after1 = repo.calls.length;

    await cubit.prefetch(start: lastMonthStart, end: lastMonthEnd);

    expect(repo.calls.length, after1);
  });

  test('quay lại kỳ còn tươi thì không gọi lại, forceRefresh thì có', () async {
    await cubit.loadTransactions(start: thisMonthStart, end: thisMonthEnd);
    await cubit.loadTransactions(start: lastMonthStart, end: lastMonthEnd);

    final before = repo.calls.length;
    await cubit.loadTransactions(start: thisMonthStart, end: thisMonthEnd);
    expect(repo.calls.length, before, reason: 'còn trong ngưỡng 2 phút');

    await cubit.loadTransactions(
        start: thisMonthStart, end: thisMonthEnd, forceRefresh: true);
    expect(repo.calls.length, greaterThan(before),
        reason: 'bấm tải lại phải bỏ qua ngưỡng còn tươi');
  });

  test('rời kỳ rồi quay lại không nối trùng dữ liệu đã tải thêm', () async {
    await cubit.loadTransactions(start: thisMonthStart, end: thisMonthEnd);
    await cubit.loadMore();

    final afterMore = (cubit.state as TransactionLoaded).transactions.length;
    expect(afterMore, 2, reason: 'trang 1 + trang 2');

    await cubit.loadTransactions(start: lastMonthStart, end: lastMonthEnd);
    await cubit.loadTransactions(start: thisMonthStart, end: thisMonthEnd);

    expect((cubit.state as TransactionLoaded).transactions.length, afterMore,
        reason: 'giữ nguyên hai trang đã tải, không đếm lại từ trang 1');
  });
}
