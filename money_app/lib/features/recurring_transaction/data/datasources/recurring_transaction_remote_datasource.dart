import '../../../../core/network/api_service.dart';
import '../../domain/entities/recurring_transaction.dart';
import '../../domain/requests/create_recurring_transaction_request.dart';
import '../../domain/requests/update_recurring_transaction_request.dart';

/// Abstract interface for recurring transaction remote data source
abstract class RecurringTransactionRemoteDataSource {
  Future<List<RecurringTransaction>> getRecurringTransactions();
  Future<RecurringTransaction> getRecurringTransaction(String id);
  Future<RecurringTransaction> createRecurringTransaction(CreateRecurringTransactionRequest request);
  Future<RecurringTransaction> updateRecurringTransaction(String id, UpdateRecurringTransactionRequest request);
  Future<void> deleteRecurringTransaction(String id);
}

/// Implementation using ApiService
class RecurringTransactionRemoteDataSourceImpl implements RecurringTransactionRemoteDataSource {
  final ApiService _apiService;

  RecurringTransactionRemoteDataSourceImpl(this._apiService);

  @override
  Future<List<RecurringTransaction>> getRecurringTransactions() async {
    final response = await _apiService.get('/recurring-transactions');
    final list = response.data as List<dynamic>;
    return list
        .map((json) => RecurringTransaction.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<RecurringTransaction> getRecurringTransaction(String id) async {
    final response = await _apiService.get('/recurring-transactions/$id');
    return RecurringTransaction.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<RecurringTransaction> createRecurringTransaction(CreateRecurringTransactionRequest request) async {
    final response = await _apiService.post(
      '/recurring-transactions',
      data: request.toJson(),
    );
    return RecurringTransaction.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<RecurringTransaction> updateRecurringTransaction(String id, UpdateRecurringTransactionRequest request) async {
    final response = await _apiService.put(
      '/recurring-transactions/$id',
      data: request.toJson(),
    );
    return RecurringTransaction.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteRecurringTransaction(String id) async {
    await _apiService.delete('/recurring-transactions/$id');
  }
}