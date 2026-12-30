import '../../../../core/utils/calendar_date.dart';
import 'budget.dart';
import 'budget_period_calculator.dart';
import 'budget_period_type.dart';

/// Suy ra các kỳ chưa được sinh của ngân sách lặp lại.
///
/// Server chỉ sinh kỳ kế tiếp khi kỳ hiện tại kết thúc. Bấm sang tháng sau mà thấy trống
/// thì người dùng tưởng "Lặp lại" không hoạt động, nên máy tự tính phần sẽ có — chỉ để
/// hiện, không ghi lại.
class BudgetProjection {
  const BudgetProjection._();

  /// Chặn vòng lặp khi dữ liệu hỏng; đủ cho ngân sách tuần nhìn trước tám năm.
  static const int _maxSteps = 420;

  /// Ngân sách có kỳ giao với [from]..[to], gồm cả các kỳ dự kiến.
  static List<Budget> inRange(List<Budget> all, DateTime from, DateTime to) => [
        ...all.where((b) => b.overlaps(from, to)),
        ..._project(all, from, to),
      ];

  static Iterable<Budget> _project(List<Budget> all, DateTime from, DateTime to) sync* {
    // Chỉ kỳ muộn nhất của mỗi chuỗi mới sinh tiếp được. Người dùng tắt "Lặp lại" ở kỳ
    // mới nhất là chuỗi dừng, dù các kỳ cũ vẫn còn mang cờ lặp lại.
    final latest = <(String?, String?, String, BudgetPeriodType), Budget>{};
    for (final b in all) {
      final key = (b.categoryId, b.walletId, b.currency, b.periodType);
      final current = latest[key];
      if (current == null || b.endDate.isAfter(current.endDate)) latest[key] = b;
    }

    for (final source in latest.values) {
      if (!source.isRecurring || !source.isActive) continue;

      var (start, end) = _next(source.periodType, source.startDate, source.endDate);
      for (var i = 0; i < _maxSteps && !start.isAfter(to); i++) {
        final candidate = _copy(source, start, end);
        final taken = all.any((b) =>
            b.categoryId == source.categoryId &&
            b.walletId == source.walletId &&
            b.currency == source.currency &&
            b.overlaps(start, end));

        if (!taken && candidate.overlaps(from, to)) yield candidate;
        (start, end) = _next(source.periodType, start, end);
      }
    }
  }

  /// Bản sao của `Budget.CalculateNextPeriod` bên api/.
  static (DateTime, DateTime) _next(BudgetPeriodType type, DateTime start, DateTime end) {
    final nextStart = DateTime(end.year, end.month, end.day + 1);
    if (type == BudgetPeriodType.custom) {
      final span = CalendarDate.daysBetween(start, end);
      return (nextStart, DateTime(nextStart.year, nextStart.month, nextStart.day + span));
    }
    return BudgetPeriodCalculator.compute(type, referenceDate: nextStart);
  }

  static Budget _copy(Budget source, DateTime start, DateTime end) => Budget(
        id: source.id,
        walletId: source.walletId,
        walletName: source.walletName,
        name: source.name,
        currency: source.currency,
        amount: source.amount,
        spentAmount: 0,
        periodType: source.periodType,
        startDate: start,
        endDate: end,
        isRecurring: true,
        categoryId: source.categoryId,
        categoryName: source.categoryName,
        createdAt: source.createdAt,
        projectedFrom: source,
      );
}
