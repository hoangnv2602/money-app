import '../../../../core/settings/month_start_cubit.dart';
import 'budget_period_type.dart';

/// Tính StartDate/EndDate của một kỳ ngân sách tại máy — bản sao rút gọn của
/// `BudgetService.ResolvePeriod` bên api/. Dùng cả lúc xem trước trong form (trước khi
/// gửi lên server) lẫn lúc tạo ngân sách offline (server mới là nguồn xác thực cuối
/// cùng, nhưng máy cần một giá trị hợp lý để hiện ngay).
///
/// Dùng `DateTime` cục bộ (không `.utc`) xuyên suốt — khớp với cách Drift trả về mọi
/// cột ngày giờ khác trong app (xem `AppDatabase`), và khớp với ý nghĩa "ngày lịch"
/// của các mốc này. Lúc gửi lên server thì giữ nguyên ngày, không quy đổi múi giờ
/// (xem `CalendarDate`).
class BudgetPeriodCalculator {
  const BudgetPeriodCalculator._();

  /// [referenceDate] bắt buộc với mọi loại kỳ trừ [BudgetPeriodType.custom], lúc đó
  /// dùng thẳng [startDate]/[endDate].
  static (DateTime start, DateTime end) compute(
    BudgetPeriodType periodType, {
    DateTime? referenceDate,
    DateTime? startDate,
    DateTime? endDate,
    int? monthStartDay,
  }) {
    if (periodType == BudgetPeriodType.custom) {
      final start = startDate!;
      final end = endDate!;
      return (
        DateTime(start.year, start.month, start.day),
        DateTime(end.year, end.month, end.day),
      );
    }

    final reference = referenceDate ?? DateTime.now();

    switch (periodType) {
      case BudgetPeriodType.week:
        // Thứ Hai tới Chủ nhật (ISO) — DateTime.weekday: Thứ Hai = 1 .. Chủ nhật = 7.
        // Cộng trừ qua thành phần ngày chứ không qua Duration: tuần có đổi giờ mùa hè thì
        // 24 tiếng không phải lúc nào cũng là một ngày.
        final start = DateTime(
            reference.year, reference.month, reference.day - reference.weekday + 1);
        return (start, DateTime(start.year, start.month, start.day + 6));

      case BudgetPeriodType.quarter:
        final quarterStartMonth = ((reference.month - 1) ~/ 3) * 3 + 1;
        final start = DateTime(reference.year, quarterStartMonth, 1);
        final end = DateTime(start.year, start.month + 3, 0);
        return (start, end);

      case BudgetPeriodType.year:
        final start = DateTime(reference.year, 1, 1);
        final end = DateTime(reference.year, 12, 31);
        return (start, end);

      case BudgetPeriodType.month:
      case BudgetPeriodType.custom:
        final day = monthStartDay ?? MonthStart.day;
        final month = reference.day < day ? reference.month - 1 : reference.month;
        return (
          DateTime(reference.year, month, day),
          DateTime(reference.year, month + 1, day - 1),
        );
    }
  }

  /// Lùi/tiến một kỳ, dùng cho hai nút mũi tên trong form — mỗi loại kỳ nhảy một bước
  /// khác nhau (7 ngày / 1 tháng / 1 quý / 1 năm). Không dùng được với Custom, vì kỳ
  /// tuỳ chỉnh không có "kỳ kế tiếp" mặc định.
  static DateTime shiftReference(BudgetPeriodType periodType, DateTime reference, int delta) {
    switch (periodType) {
      case BudgetPeriodType.week:
        return DateTime(reference.year, reference.month, reference.day + 7 * delta);
      case BudgetPeriodType.quarter:
        return DateTime(reference.year, reference.month + 3 * delta, 15);
      case BudgetPeriodType.year:
        return DateTime(reference.year + delta, reference.month, 15);
      case BudgetPeriodType.month:
      case BudgetPeriodType.custom:
        return DateTime(reference.year, reference.month + delta, MonthStart.day);
    }
  }
}
