import '../../../../core/network/api_service.dart';
import '../../domain/entities/budget.dart';
import '../../domain/requests/create_budget_request.dart';
import '../../domain/requests/update_budget_request.dart';

/// Abstract interface for budget remote data source
abstract class BudgetRemoteDataSource {
  /// Ngân sách của người đang đăng nhập. walletId chỉ để lọc thêm — ngân sách thuộc
  /// về người dùng chứ không thuộc ví.
  Future<List<Budget>> getBudgets({int? month, int? year, String? walletId});
  Future<Budget> getBudget(String id);
  Future<Budget> createBudget(CreateBudgetRequest request);
  Future<Budget> updateBudget(String id, UpdateBudgetRequest request);
  Future<void> deleteBudget(String id);
}

/// Implementation using ApiService
class BudgetRemoteDataSourceImpl implements BudgetRemoteDataSource {
  final ApiService _apiService;

  BudgetRemoteDataSourceImpl(this._apiService);

  @override
  Future<List<Budget>> getBudgets({int? month, int? year, String? walletId}) async {
    final query = <String, dynamic>{};
    if (month != null && year != null) {
      query['month'] = month;
      query['year'] = year;
    }
    if (walletId != null) {
      query['walletId'] = walletId;
    }

    final response = await _apiService.get(
      '/budgets',
      queryParameters: query.isEmpty ? null : query,
    );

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
  Future<Budget> createBudget(CreateBudgetRequest request) async {
    final response = await _apiService.post('/budgets', data: request.toJson());
    return Budget.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<Budget> updateBudget(String id, UpdateBudgetRequest request) async {
    final response = await _apiService.put('/budgets/$id', data: request.toJson());
    return Budget.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteBudget(String id) async {
    await _apiService.delete('/budgets/$id');
  }
}