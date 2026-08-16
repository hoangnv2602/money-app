import '../../domain/entities/budget.dart';
import '../../domain/repositories/budget_repository.dart';
import '../datasources/budget_remote_datasource.dart';

/// Budget repository implementation
class BudgetRepositoryImpl implements BudgetRepository {
  final BudgetRemoteDataSource _remoteDataSource;

  BudgetRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<Budget>> getBudgets({int? month, int? year, String? walletId}) async {
    return _remoteDataSource.getBudgets(month: month, year: year, walletId: walletId);
  }

  @override
  Future<Budget> getBudget(String id) async {
    return _remoteDataSource.getBudget(id);
  }

  @override
  Future<Budget> createBudget(Map<String, dynamic> data) async {
    return _remoteDataSource.createBudget(
      name: data['name'] as String,
      amount: (data['amount'] as num).toDouble(),
      month: data['month'] as int,
      year: data['year'] as int,
      categoryId: data['categoryId'] as String?,
      walletId: data['walletId'] as String?,
    );
  }

  @override
  Future<Budget> updateBudget(String id, Map<String, dynamic> data) async {
    return _remoteDataSource.updateBudget(id, data);
  }

  @override
  Future<void> deleteBudget(String id) async {
    await _remoteDataSource.deleteBudget(id);
  }
}