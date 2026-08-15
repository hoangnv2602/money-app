import '../../domain/entities/recurring_transaction.dart';
import '../../domain/repositories/recurring_repository.dart';
import '../datasources/recurring_remote_datasource.dart';

/// Recurring transaction repository implementation
class RecurringRepositoryImpl implements RecurringRepository {
  final RecurringRemoteDataSource _remoteDataSource;

  RecurringRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<RecurringTransaction>> getRecurringTransactions() async {
    return _remoteDataSource.getRecurringTransactions();
  }

  @override
  Future<RecurringTransaction> getRecurringTransaction(String id) async {
    return _remoteDataSource.getRecurringTransaction(id);
  }

  @override
  Future<RecurringTransaction> createRecurringTransaction(
    Map<String, dynamic> data,
  ) async {
    return _remoteDataSource.createRecurringTransaction(data);
  }

  @override
  Future<RecurringTransaction> updateRecurringTransaction(
    String id,
    Map<String, dynamic> data,
  ) async {
    return _remoteDataSource.updateRecurringTransaction(id, data);
  }

  @override
  Future<void> deleteRecurringTransaction(String id) async {
    await _remoteDataSource.deleteRecurringTransaction(id);
  }
}