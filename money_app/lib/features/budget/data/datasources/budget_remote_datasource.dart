import '../../../../core/network/api_service.dart';
import '../../domain/entities/budget.dart';

/// Abstract interface for budget remote data source
abstract class BudgetRemoteDataSource {
  /// Ngân sách của người đang đăng nhập. walletId chỉ để lọc thêm — ngân sách thuộc
  /// về người dùng chứ không thuộc ví.
  Future<List<Budget>> getBudgets({int? month, int? year, String? walletId});
  Future<Budget> getBudget(String id);
  Future<Budget> createBudget({
    required String name,
    required double amount,
    required int month,
    required int year,
    String? categoryId,
    String? walletId,
  });
  Future<Budget> updateBudget(String id, Map<String, dynamic> data);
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
  Future<Budget> createBudget({
    required String name,
    required double amount,
    required int month,
    required int year,
    String? categoryId,
    String? walletId,
  }) async {
    final response = await _apiService.post(
      '/budgets',
      data: {
        'name': name,
        'amount': amount,
        'month': month,
        'year': year,
        'categoryId': categoryId,
        // Bỏ trống = ngân sách áp dụng cho mọi ví.
        'walletId': walletId,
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