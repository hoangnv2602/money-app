import '../../domain/entities/transaction.dart';
import '../../domain/entities/transaction_totals.dart';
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
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int pageSize = 50,
  }) async {
    try {
      // Try remote first
      final transactions = await remoteDataSource.getTransactions(
        walletId: walletId,
        startDate: startDate,
        endDate: endDate,
        page: page,
        pageSize: pageSize,
      );
      // Cache locally
      await localDataSource.saveTransactions(transactions);
      return transactions;
    } catch (e) {
      // Cùng lý do như ở WalletRepositoryImpl: cache rỗng thì để lỗi nổi lên,
      // đừng giả vờ là người dùng không có giao dịch nào.
      final cached = await localDataSource.getTransactions(
        walletId: walletId,
        startDate: startDate,
        endDate: endDate,
      );
      if (cached.isEmpty) rethrow;

      return cached;
    }
  }

  @override
  Future<TransactionTotals> getTotals({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return remoteDataSource.getTotals(
      walletId: walletId,
      startDate: startDate,
      endDate: endDate,
    );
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
      walletId: data['walletId'] as String,
      categoryId: data['categoryId'] as String,
      description: data['description'] as String,
      amount: (data['amount'] as num).toDouble(),
      transactionType: data['transactionType'] as int,
      transactionDate: data['transactionDate'] as DateTime,
      note: data['note'] as String?,
    );
    await localDataSource.saveTransaction(result);
    return result;
  }

  @override
  Future<void> createTransfer(Map<String, dynamic> data) async {
    await remoteDataSource.createTransfer(
      fromWalletId: data['fromWalletId'] as String,
      toWalletId: data['toWalletId'] as String,
      amount: (data['amount'] as num).toDouble(),
      receivedAmount: (data['receivedAmount'] as num?)?.toDouble(),
      transactionDate: data['transactionDate'] as DateTime,
      description: data['description'] as String?,
      note: data['note'] as String?,
    );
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