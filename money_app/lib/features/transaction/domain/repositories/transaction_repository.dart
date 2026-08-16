import '../entities/transaction.dart';
import '../entities/transaction_totals.dart';

abstract class TransactionRepository {
  /// Sổ giao dịch. walletId null = gộp mọi ví của người dùng.
  ///
  /// Mặc định trả ngay dữ liệu trong máy rồi làm mới ở nền. [forceRefresh] để chờ mạng
  /// thật sự — dùng cho nút tải lại, nếu không thì bấm tải lại chỉ nhận lại đúng dữ
  /// liệu vừa xem.
  Future<List<Transaction>> getTransactions({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int pageSize = 50,
    bool forceRefresh = false,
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
