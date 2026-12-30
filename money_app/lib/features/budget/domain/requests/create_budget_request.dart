import '../../../../core/utils/calendar_date.dart';
import '../entities/budget_period_type.dart';

/// Trùng với `CreateBudgetRequest` bên api/src/DDD.Application.Contracts/Budgets/.
class CreateBudgetRequest {
  /// Id do client sinh để tạo được ngân sách lúc không có mạng.
  final String? id;

  /// Bỏ trống = ngân sách áp dụng cho mọi ví.
  final String? walletId;

  final String name;

  /// Bỏ trống = lấy theo ví được bó, hoặc ví mặc định của người dùng.
  final String? currency;

  final double amount;

  /// Bỏ trống = ngân sách tổng, không bó theo danh mục.
  final String? categoryId;

  final BudgetPeriodType periodType;

  /// Mốc ngày để server tự căn về đầu/cuối kỳ chứa ngày này — bắt buộc với mọi loại kỳ
  /// trừ [BudgetPeriodType.custom]. Server tự tính StartDate/EndDate, không nhận hai
  /// mốc đó thô cho các loại kỳ theo lịch.
  final DateTime? referenceDate;

  /// Chỉ dùng khi periodType = custom.
  final DateTime? startDate;
  final DateTime? endDate;

  /// Hết kỳ này thì server tự tạo kỳ kế tiếp cùng độ dài, cùng hạn mức.
  final bool isRecurring;

  const CreateBudgetRequest({
    this.id,
    this.walletId,
    required this.name,
    this.currency,
    required this.amount,
    this.categoryId,
    required this.periodType,
    this.referenceDate,
    this.startDate,
    this.endDate,
    this.isRecurring = false,
  });

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        if (walletId != null) 'walletId': walletId,
        'name': name,
        if (currency != null) 'currency': currency,
        'amount': amount,
        if (categoryId != null) 'categoryId': categoryId,
        'periodType': periodType.value,
        if (referenceDate != null) 'referenceDate': CalendarDate.toWire(referenceDate!),
        if (startDate != null) 'startDate': CalendarDate.toWire(startDate!),
        if (endDate != null) 'endDate': CalendarDate.toWire(endDate!),
        'isRecurring': isRecurring,
      };
}
