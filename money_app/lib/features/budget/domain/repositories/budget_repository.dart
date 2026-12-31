import '../entities/budget.dart';
import '../requests/create_budget_request.dart';
import '../requests/update_budget_request.dart';

abstract class BudgetRepository {
  /// Toàn bộ ngân sách của người dùng, mọi kỳ; walletId chỉ là bộ lọc thêm.
  ///
  /// [forceRefresh] để chờ mạng thay vì trả ngay dữ liệu trong máy.
  Future<List<Budget>> getBudgets({
    String? walletId,
    bool forceRefresh = false,
  });

  /// Ngân sách có kỳ giao với [from]..[to], gồm cả các kỳ dự kiến của ngân sách lặp lại
  /// (xem [Budget.isProjected]).
  Future<List<Budget>> getBudgetsInRange(DateTime from, DateTime to);

  /// Ngân sách đã kết thúc trước [today], mới nhất đứng đầu.
  Future<List<Budget>> getFinishedBudgets(DateTime today);
  Future<Budget> getBudget(String id);
  Future<Budget> createBudget(CreateBudgetRequest request);
  Future<Budget> updateBudget(String id, UpdateBudgetRequest request);
  Future<void> deleteBudget(String id);
}
