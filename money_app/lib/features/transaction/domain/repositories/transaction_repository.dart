import '../entities/transaction.dart';
import '../entities/transaction_totals.dart';

abstract class TransactionRepository {
  /// Sổ giao dịch. walletId null = gộp mọi ví của người dùng.
  Future<List<Transaction>> getTransactions({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int pageSize = 50,
  });

  /// Tổng thu/chi của phạm vi đang xem; bỏ trống ngày = toàn bộ lịch sử.
  Future<TransactionTotals> getTotals({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
  });

  Future<Transaction> getTransaction(String id);
  Future<Transaction> createTransaction(Map<String, dynamic> data);
  Future<void> createTransfer(Map<String, dynamic> data);
  Future<Transaction> updateTransaction(String id, Map<String, dynamic> data);
  Future<void> deleteTransaction(String id);
}
