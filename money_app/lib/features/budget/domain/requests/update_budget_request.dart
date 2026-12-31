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

  Budget applyTo(Budget budget) => budget.edited(
        name: name,
        amount: amount,
        isActive: isActive,
        isRecurring: isRecurring,
      );

  Map<String, dynamic> toJson() => {
        if (name != null) 'name': name,
        if (amount != null) 'amount': amount,
        if (isActive != null) 'isActive': isActive,
        if (isRecurring != null) 'isRecurring': isRecurring,
      };
}
