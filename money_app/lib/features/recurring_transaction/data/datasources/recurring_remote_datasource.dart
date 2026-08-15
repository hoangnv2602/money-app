import '../../../../core/network/api_service.dart';
import '../../domain/entities/recurring_transaction.dart';

/// Abstract interface for recurring transaction remote data source
abstract class RecurringRemoteDataSource {
  Future<List<RecurringTransaction>> getRecurringTransactions();
  Future<RecurringTransaction> getRecurringTransaction(String id);
  Future<RecurringTransaction> createRecurringTransaction(Map<String, dynamic> data);
  Future<RecurringTransaction> updateRecurringTransaction(String id, Map<String, dynamic> data);
  Future<void> deleteRecurringTransaction(String id);
}

/// Implementation using ApiService
class RecurringRemoteDataSourceImpl implements RecurringRemoteDataSource {
  final ApiService _apiService;

  RecurringRemoteDataSourceImpl(this._apiService);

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
  Future<RecurringTransaction> createRecurringTransaction(
    Map<String, dynamic> data,
  ) async {
    final response = await _apiService.post(
      '/recurring-transactions',
      data: data,
    );
    return RecurringTransaction.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<RecurringTransaction> updateRecurringTransaction(
    String id,
    Map<String, dynamic> data,
  ) async {
    final response = await _apiService.put(
      '/recurring-transactions/$id',
      data: data,
    );
    return RecurringTransaction.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteRecurringTransaction(String id) async {
    await _apiService.delete('/recurring-transactions/$id');
  }
}