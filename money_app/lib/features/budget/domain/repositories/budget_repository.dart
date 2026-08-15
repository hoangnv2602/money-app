import '../entities/budget.dart';

abstract class BudgetRepository {
  Future<List<Budget>> getBudgets({String? bookId, int? month, int? year});
  Future<Budget> getBudget(String id);
  Future<Budget> createBudget(Map<String, dynamic> data);
  Future<Budget> updateBudget(String id, Map<String, dynamic> data);
  Future<void> deleteBudget(String id);
}