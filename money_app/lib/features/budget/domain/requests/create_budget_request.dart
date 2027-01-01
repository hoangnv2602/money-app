import '../../../../core/utils/calendar_date.dart';
import '../../../../core/settings/month_start_cubit.dart';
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

  /// Các danh mục khác cùng chung hạn mức với [categoryId].
  final List<String> extraCategoryIds;

  /// Ngân sách cho mọi danh mục chưa có ngân sách riêng; khi đó không chọn danh mục nào.
  final bool isRemaining;

  final BudgetPeriodType periodType;

  /// Ngày bắt đầu tháng người dùng đặt ở Cài Đặt; server cần để căn kỳ tháng giống máy.
  final int monthStartDay;

  /// Mốc ngày để server tự căn về đầu/cuối kỳ chứa ngày này — bắt buộc với mọi loại kỳ
  /// trừ [BudgetPeriodType.custom]. Server tự tính StartDate/EndDate, không nhận hai
  /// mốc đó thô cho các loại kỳ theo lịch.
  final DateTime? referenceDate;

  /// Chỉ dùng khi periodType = custom.
  final DateTime? startDate;
  final DateTime? endDate;

  /// Hết kỳ này thì server tự tạo kỳ kế tiếp cùng độ dài, cùng hạn mức.
  final bool isRecurring;

  CreateBudgetRequest({
    this.id,
    this.walletId,
    required this.name,
    this.currency,
    required this.amount,
    this.categoryId,
    this.extraCategoryIds = const [],
    this.isRemaining = false,
    required this.periodType,
    this.referenceDate,
    this.startDate,
    this.endDate,
    this.isRecurring = false,
    int? monthStartDay,
  }) : monthStartDay = monthStartDay ?? MonthStart.day;

  /// Chốt luôn loại tiền: gửi sau mà ví mặc định đã đổi thì server suy ra loại tiền khác với bản ở máy.
  CreateBudgetRequest withIdentity(String id, String currency) => CreateBudgetRequest(
        id: id,
        walletId: walletId,
        name: name,
        currency: currency,
        amount: amount,
        categoryId: categoryId,
        extraCategoryIds: extraCategoryIds,
        isRemaining: isRemaining,
        periodType: periodType,
        monthStartDay: monthStartDay,
        referenceDate: referenceDate,
        startDate: startDate,
        endDate: endDate,
        isRecurring: isRecurring,
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        if (walletId != null) 'walletId': walletId,
        'name': name,
        if (currency != null) 'currency': currency,
        'amount': amount,
        if (categoryId != null) 'categoryId': categoryId,
        if (extraCategoryIds.isNotEmpty) 'extraCategoryIds': extraCategoryIds,
        if (isRemaining) 'isRemaining': true,
        'periodType': periodType.value,
        'monthStartDay': monthStartDay,
        if (referenceDate != null) 'referenceDate': CalendarDate.toWire(referenceDate!),
        if (startDate != null) 'startDate': CalendarDate.toWire(startDate!),
        if (endDate != null) 'endDate': CalendarDate.toWire(endDate!),
        'isRecurring': isRecurring,
      };
}
