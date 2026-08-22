import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';
import 'package:money_app/features/transaction/domain/entities/transaction_totals.dart';
import 'package:money_app/features/transaction/domain/repositories/transaction_repository.dart';
import 'package:money_app/features/transaction/domain/requests/create_transaction_request.dart';
import 'package:money_app/features/transaction/domain/requests/create_transfer_request.dart';
import 'package:money_app/features/transaction/domain/requests/update_transaction_request.dart';
import 'package:money_app/features/transaction/presentation/cubit/transaction_cubit.dart';

/// Ghi lại mốc cuối của từng lượt đọc, để biết cubit hỏi kho dữ liệu khoảng nào.
class _RecordingRepository implements TransactionRepository {
  final List<DateTime?> ends = [];

  @override
  Future<List<Transaction>> getTransactions({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int pageSize = 50,
    bool forceRefresh = false,
  }) async {
    ends.add(endDate);
    return const [];
  }

  @override
  Future<TransactionTotals> getTotals({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
  }) async =>
      const TransactionTotals();

  @override
  Future<Transaction> getTransaction(String id) => throw UnimplementedError();
  @override
  Future<Transaction> createTransaction(CreateTransactionRequest request) =>
      throw UnimplementedError();
  @override
  Future<List<Transaction>> createTransfer(CreateTransferRequest request) =>
      throw UnimplementedError();
  @override
  Future<Transaction> updateTransaction(String id, UpdateTransactionRequest request) =>
      throw UnimplementedError();
  @override
  Future<void> deleteTransaction(String id) => throw UnimplementedError();
}

void main() {
  final start = DateTime(2026, 8, 1);

  /// Kỳ "Tháng này" dừng ở thời điểm hiện tại, nên mốc cuối trôi theo đồng hồ. Màn hình
  /// tính mốc đó một lần lúc dựng; nếu cubit giữ nguyên mốc cũ cho mọi lượt nạp lại thì
  /// khoản vừa ghi nằm sau mốc và biến mất — chuyển tiền xong không thấy tiền đâu.
  test('nạp lại thì hỏi lại mốc cuối, không dùng mốc lúc mở màn hình', () async {
    final repo = _RecordingRepository();
    final cubit = TransactionCubit(repo);
    addTearDown(cubit.close);

    var now = DateTime(2026, 8, 22, 14, 19);
    cubit.currentRange = () => (start: start, end: now);

    await cubit.loadTransactions(start: start, end: now);
    expect(repo.ends.last, DateTime(2026, 8, 22, 14, 19));

    // Người dùng chuyển tiền lúc 14:21, sau mốc của lượt nạp đầu.
    now = DateTime(2026, 8, 22, 14, 21);
    await cubit.reloadNow();

    expect(repo.ends.last, DateTime(2026, 8, 22, 14, 21),
        reason: 'mốc cũ 14:19 sẽ lọc mất khoản ghi lúc 14:21');
  });

  test('không khai currentRange thì giữ nguyên mốc của lượt nạp gần nhất', () async {
    final repo = _RecordingRepository();
    final cubit = TransactionCubit(repo);
    addTearDown(cubit.close);

    final end = DateTime(2026, 7, 31, 23, 59, 59);
    await cubit.loadTransactions(start: DateTime(2026, 7), end: end);
    await cubit.reloadNow();

    expect(repo.ends.last, end);
  });
}
