/// Trùng với `CreateRecurringRuleRequest` bên
/// api/src/DDD.Application.Contracts/RecurringRules/.
class CreateRecurringTransactionRequest {
  final String categoryId;

  /// Bỏ trống thì server dùng ví mặc định của người dùng.
  final String? walletId;

  final String description;
  final double amount;

  /// 1=Thu nhập, 2=Chi tiêu, 3=Vay/Nợ.
  final int transactionType;

  /// 1=Ngày, 2=Tuần, 3=Hai tuần, 4=Tháng, 5=Quý, 6=Năm.
  final int frequency;

  /// Ngày trong tháng (1-31) cho chu kỳ tháng/quý/năm. Bỏ trống thì lấy theo [startDate].
  final int? dayOfMonth;

  final DateTime startDate;
  final DateTime? endDate;

  const CreateRecurringTransactionRequest({
    required this.categoryId,
    this.walletId,
    required this.description,
    required this.amount,
    required this.transactionType,
    this.frequency = 4,
    this.dayOfMonth,
    required this.startDate,
    this.endDate,
  });

  Map<String, dynamic> toJson() => {
        'categoryId': categoryId,
        if (walletId != null) 'walletId': walletId,
        'description': description,
        'amount': amount,
        'transactionType': transactionType,
        'frequency': frequency,
        if (dayOfMonth != null) 'dayOfMonth': dayOfMonth,
        'startDate': startDate.toIso8601String(),
        if (endDate != null) 'endDate': endDate!.toIso8601String(),
      };
}
