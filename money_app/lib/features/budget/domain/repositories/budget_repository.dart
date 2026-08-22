import '../entities/budget.dart';
import '../requests/create_budget_request.dart';
import '../requests/update_budget_request.dart';

abstract class BudgetRepository {
  /// Ngân sách của người đang đăng nhập; walletId chỉ là bộ lọc thêm.
  ///
  /// [forceRefresh] để chờ mạng thay vì trả ngay dữ liệu trong máy.
  Future<List<Budget>> getBudgets({
    int? month,
    int? year,
    String? walletId,
    bool forceRefresh = false,
  });

  Future<Budget> getBudget(String id);
  Future<Budget> createBudget(CreateBudgetRequest request);
  Future<Budget> updateBudget(String id, UpdateBudgetRequest request);
  Future<void> deleteBudget(String id);
}
