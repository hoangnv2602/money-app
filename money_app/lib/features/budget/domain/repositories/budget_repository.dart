import '../entities/budget.dart';

abstract class BudgetRepository {
  /// Ngân sách của người đang đăng nhập; walletId chỉ là bộ lọc thêm.
  Future<List<Budget>> getBudgets({int? month, int? year, String? walletId});

  Future<Budget> getBudget(String id);
  Future<Budget> createBudget(Map<String, dynamic> data);
  Future<Budget> updateBudget(String id, Map<String, dynamic> data);
  Future<void> deleteBudget(String id);
}
