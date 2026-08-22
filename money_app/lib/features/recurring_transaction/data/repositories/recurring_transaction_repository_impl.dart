import '../../domain/entities/recurring_transaction.dart';
import '../../domain/repositories/recurring_transaction_repository.dart';
import '../datasources/recurring_transaction_remote_datasource.dart';
import '../../domain/requests/create_recurring_transaction_request.dart';
import '../../domain/requests/update_recurring_transaction_request.dart';

/// Recurring transaction repository implementation
class RecurringTransactionRepositoryImpl implements RecurringTransactionRepository {
  final RecurringTransactionRemoteDataSource _remoteDataSource;

  RecurringTransactionRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<RecurringTransaction>> getRecurringTransactions() async {
    return _remoteDataSource.getRecurringTransactions();
  }

  @override
  Future<RecurringTransaction> getRecurringTransaction(String id) async {
    return _remoteDataSource.getRecurringTransaction(id);
  }

  @override
  Future<RecurringTransaction> createRecurringTransaction(CreateRecurringTransactionRequest request) async {
    return _remoteDataSource.createRecurringTransaction(request);
  }

  @override
  Future<RecurringTransaction> updateRecurringTransaction(String id, UpdateRecurringTransactionRequest request) async {
    return _remoteDataSource.updateRecurringTransaction(id, request);
  }

  @override
  Future<void> deleteRecurringTransaction(String id) async {
    await _remoteDataSource.deleteRecurringTransaction(id);
  }
}