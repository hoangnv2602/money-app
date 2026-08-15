import '../entities/recurring_transaction.dart';

abstract class RecurringRepository {
  Future<List<RecurringTransaction>> getRecurringTransactions();
  Future<RecurringTransaction> getRecurringTransaction(String id);
  Future<RecurringTransaction> createRecurringTransaction(Map<String, dynamic> data);
  Future<RecurringTransaction> updateRecurringTransaction(String id, Map<String, dynamic> data);
  Future<void> deleteRecurringTransaction(String id);
}
