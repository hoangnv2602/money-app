/// Trùng với `UpdateBudgetRequest` bên api/src/DDD.Application.Contracts/Budgets/.
///
/// Trường nào null là "không đổi".
class UpdateBudgetRequest {
  final String? name;
  final double? amount;
  final bool? isActive;

  const UpdateBudgetRequest({this.name, this.amount, this.isActive});

  Map<String, dynamic> toJson() => {
        if (name != null) 'name': name,
        if (amount != null) 'amount': amount,
        if (isActive != null) 'isActive': isActive,
      };
}
