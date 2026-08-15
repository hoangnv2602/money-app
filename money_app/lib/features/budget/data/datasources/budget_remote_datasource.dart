import '../../../../core/network/api_service.dart';
import '../../domain/entities/budget.dart';

/// Abstract interface for budget remote data source
abstract class BudgetRemoteDataSource {
  Future<List<Budget>> getBudgets({String? bookId, int? month, int? year});
  Future<Budget> getBudget(String id);
  Future<Budget> createBudget({
    required String bookId,
    required String name,
    required double amount,
    required int month,
    required int year,
    String? categoryId,
  });
  Future<Budget> updateBudget(String id, Map<String, dynamic> data);
  Future<void> deleteBudget(String id);
}

/// Implementation using ApiService
class BudgetRemoteDataSourceImpl implements BudgetRemoteDataSource {
  final ApiService _apiService;

  BudgetRemoteDataSourceImpl(this._apiService);

  @override
  Future<List<Budget>> getBudgets({String? bookId, int? month, int? year}) async {
    final targetBookId = bookId ?? '1';

    if (month != null && year != null) {
      final response = await _apiService.get(
        '/budgets/book/$targetBookId?month=$month&year=$year',
      );
      final list = response.data as List<dynamic>;
      return list
          .map((json) => Budget.fromJson(json as Map<String, dynamic>))
          .toList();
    }

    final response = await _apiService.get('/budgets/book/$targetBookId');
    final list = response.data as List<dynamic>;
    return list
        .map((json) => Budget.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Budget> getBudget(String id) async {
    final response = await _apiService.get('/budgets/$id');
    return Budget.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<Budget> createBudget({
    required String bookId,
    required String name,
    required double amount,
    required int month,
    required int year,
    String? categoryId,
  }) async {
    final response = await _apiService.post(
      '/budgets',
      data: {
        'bookId': bookId,
        'name': name,
        'amount': amount,
        'month': month,
        'year': year,
        'categoryId': categoryId,
      },
    );
    return Budget.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<Budget> updateBudget(String id, Map<String, dynamic> data) async {
    final response = await _apiService.put('/budgets/$id', data: data);
    return Budget.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteBudget(String id) async {
    await _apiService.delete('/budgets/$id');
  }
}