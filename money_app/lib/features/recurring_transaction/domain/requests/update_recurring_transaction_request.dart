/// Trùng với `UpdateRecurringRuleRequest` bên
/// api/src/DDD.Application.Contracts/RecurringRules/.
///
/// Trường nào null là "không đổi".
class UpdateRecurringTransactionRequest {
  final String? description;
  final double? amount;
  final int? frequency;
  final int? dayOfMonth;
  final bool? isActive;

  /// Bỏ qua kỳ hoá đơn có hạn này mà không ghi giao dịch.
  final DateTime? skipDueDate;

  const UpdateRecurringTransactionRequest({
    this.description,
    this.amount,
    this.frequency,
    this.dayOfMonth,
    this.isActive,
    this.skipDueDate,
  });

  Map<String, dynamic> toJson() => {
        if (description != null) 'description': description,
        if (amount != null) 'amount': amount,
        if (frequency != null) 'frequency': frequency,
        if (dayOfMonth != null) 'dayOfMonth': dayOfMonth,
        if (isActive != null) 'isActive': isActive,
        if (skipDueDate != null) 'skipDueDate': skipDueDate!.toUtc().toIso8601String(),
      };
}
