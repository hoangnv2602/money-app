import '../entities/transaction.dart';

abstract class TransactionRepository {
  Future<List<Transaction>> getTransactions({String? bookId, DateTime? startDate, DateTime? endDate});
  Future<List<Transaction>> getTransactionsByWallet(String walletId);
  Future<Transaction> getTransaction(String id);
  Future<Transaction> createTransaction(Map<String, dynamic> data);
  Future<Transaction> updateTransaction(String id, Map<String, dynamic> data);
  Future<void> deleteTransaction(String id);
}