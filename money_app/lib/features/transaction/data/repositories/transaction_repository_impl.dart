import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/transaction_remote_datasource.dart';
import '../../../transaction/data/datasources/transaction_local_datasource.dart';

/// Transaction repository with offline-first approach
class TransactionRepositoryImpl implements TransactionRepository {
  final TransactionRemoteDataSource remoteDataSource;
  final TransactionLocalDataSource localDataSource;

  TransactionRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<List<Transaction>> getTransactions({
    String? bookId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      // Try remote first
      final transactions = await remoteDataSource.getTransactions(
        bookId: bookId,
        startDate: startDate,
        endDate: endDate,
      );
      // Cache locally
      await localDataSource.saveTransactions(transactions);
      return transactions;
    } catch (e) {
      // Fallback to local cache
      return localDataSource.getTransactions(
        bookId: bookId,
        startDate: startDate,
        endDate: endDate,
      );
    }
  }

  @override
  Future<List<Transaction>> getTransactionsByWallet(String walletId) async {
    try {
      return await remoteDataSource.getTransactionsByWallet(walletId);
    } catch (e) {
      return [];
    }
  }

  @override
  Future<Transaction> getTransaction(String id) async {
    try {
      return await remoteDataSource.getTransaction(id);
    } catch (e) {
      final cached = await localDataSource.getTransaction(id);
      if (cached != null) return cached;
      rethrow;
    }
  }

  @override
  Future<Transaction> createTransaction(Map<String, dynamic> data) async {
    final result = await remoteDataSource.createTransaction(
      bookId: data['bookId'] as String,
      walletId: data['walletId'] as String?,
      categoryId: data['categoryId'] as String,
      description: data['description'] as String,
      amount: (data['amount'] as num).toDouble(),
      transactionType: data['transactionType'] as int,
      transactionDate: data['transactionDate'] as DateTime,
      note: data['note'] as String?,
      color: data['color'] as String?,
    );
    await localDataSource.saveTransaction(result);
    return result;
  }

  @override
  Future<Transaction> updateTransaction(
    String id,
    Map<String, dynamic> data,
  ) async {
    return remoteDataSource.updateTransaction(id, data);
  }

  @override
  Future<void> deleteTransaction(String id) async {
    await remoteDataSource.deleteTransaction(id);
    await localDataSource.deleteTransaction(id);
  }
}