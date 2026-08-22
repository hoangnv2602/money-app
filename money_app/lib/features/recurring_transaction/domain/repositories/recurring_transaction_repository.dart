import '../entities/recurring_transaction.dart';
import '../requests/create_recurring_transaction_request.dart';
import '../requests/update_recurring_transaction_request.dart';

abstract class RecurringTransactionRepository {
  Future<List<RecurringTransaction>> getRecurringTransactions();
  Future<RecurringTransaction> getRecurringTransaction(String id);
  Future<RecurringTransaction> createRecurringTransaction(CreateRecurringTransactionRequest request);
  Future<RecurringTransaction> updateRecurringTransaction(String id, UpdateRecurringTransactionRequest request);
  Future<void> deleteRecurringTransaction(String id);
}
