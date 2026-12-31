import '../entities/budget.dart';

/// Trùng với `UpdateBudgetRequest` bên api/src/DDD.Application.Contracts/Budgets/.
///
/// Trường nào null là "không đổi".
class UpdateBudgetRequest {
  final String? name;
  final double? amount;
  final bool? isActive;

  /// Bật/tắt lặp lại — kỳ, độ dài và loại kỳ vẫn cố định từ lúc tạo, không đổi được.
  final bool? isRecurring;

  const UpdateBudgetRequest({this.name, this.amount, this.isActive, this.isRecurring});

  Budget applyTo(Budget budget) => Budget(
        id: budget.id,
        walletId: budget.walletId,
        walletName: budget.walletName,
        name: name ?? budget.name,
        currency: budget.currency,
        amount: amount ?? budget.amount,
        spentAmount: budget.spentAmount,
        periodType: budget.periodType,
        startDate: budget.startDate,
        endDate: budget.endDate,
        isRecurring: isRecurring ?? budget.isRecurring,
        categoryId: budget.categoryId,
        categoryName: budget.categoryName,
        isActive: isActive ?? budget.isActive,
        createdAt: budget.createdAt,
      );

  Map<String, dynamic> toJson() => {
        if (name != null) 'name': name,
        if (amount != null) 'amount': amount,
        if (isActive != null) 'isActive': isActive,
        if (isRecurring != null) 'isRecurring': isRecurring,
      };
}
