import '../entities/recurring_transaction.dart';
import '../requests/create_recurring_transaction_request.dart';
import '../requests/update_recurring_transaction_request.dart';

abstract class RecurringTransactionRepository {
  Future<List<RecurringTransaction>> getRecurringTransactions();

  /// Bản trong máy, không gọi mạng.
  Future<List<RecurringTransaction>> getLocalRecurringTransactions();

  /// Bản lưu trong máy để hiện ngay trong lúc hỏi server; null khi máy chưa từng tải.
  Future<List<RecurringTransaction>?> getSavedRecurringTransactions();

  /// Hoá đơn đang dùng, gần hạn nhất đứng trước. Đọc trong máy.
  Stream<List<RecurringTransaction>> watchActiveBills();

  /// Hoá đơn vừa được trả bằng một giao dịch. Server tự chuyển kỳ khi nhận giao dịch đó, ở đây chỉ
  /// sửa bản trong máy cho khớp.
  Future<void> markBillPaid(String id, DateTime dueDate);

  Future<RecurringTransaction> getRecurringTransaction(String id);
  Future<RecurringTransaction> createRecurringTransaction(CreateRecurringTransactionRequest request);
  Future<RecurringTransaction> updateRecurringTransaction(String id, UpdateRecurringTransactionRequest request);
  Future<void> deleteRecurringTransaction(String id);
}
