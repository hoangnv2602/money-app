import '../../domain/entities/budget.dart';
import '../../domain/repositories/budget_repository.dart';
import '../datasources/budget_remote_datasource.dart';

/// Budget repository implementation
class BudgetRepositoryImpl implements BudgetRepository {
  final BudgetRemoteDataSource _remoteDataSource;

  BudgetRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<Budget>> getBudgets({String? bookId, int? month, int? year}) async {
    return _remoteDataSource.getBudgets(bookId: bookId, month: month, year: year);
  }

  @override
  Future<Budget> getBudget(String id) async {
    return _remoteDataSource.getBudget(id);
  }

  @override
  Future<Budget> createBudget(Map<String, dynamic> data) async {
    return _remoteDataSource.createBudget(
      bookId: data['bookId'] as String,
      name: data['name'] as String,
      amount: (data['amount'] as num).toDouble(),
      month: data['month'] as int,
      year: data['year'] as int,
      categoryId: data['categoryId'] as String?,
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