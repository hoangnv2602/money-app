import 'dart:math' as math;

import '../../../../core/utils/calendar_date.dart';
import 'budget.dart';
import 'budget_period_type.dart';

/// Nhịp chi của một ngân sách so với thời gian đã trôi qua trong kỳ.
enum BudgetPace { onTrack, fast, over }

/// Các con số suy ra từ một danh sách ngân sách. Tách khỏi widget vì màn Ngân sách, trang
/// chủ và form thêm giao dịch cùng dùng — mỗi nơi tự tính thì sớm muộn cũng lệch nhau.
class BudgetOverview {
  const BudgetOverview._();

  /// Phần kỳ đã trôi qua, tính cả hôm nay (0..1).
  static double elapsedShare(Budget b, DateTime now) {
    final total = CalendarDate.daysBetween(b.startDate, b.endDate) + 1;
    final passed = CalendarDate.daysBetween(b.startDate, now) + 1;
    return (passed / total).clamp(0.0, 1.0);
  }

  static BudgetPace pace(Budget b, DateTime now) {
    if (b.isOverspent) return BudgetPace.over;
    if (b.amount <= 0) return BudgetPace.onTrack;
    return b.spentAmount / b.amount > elapsedShare(b, now)
        ? BudgetPace.fast
        : BudgetPace.onTrack;
  }

  /// Số ngày còn lại, tính cả hôm nay — hôm nay vẫn còn được chi.
  static int daysLeft(Budget b, DateTime now) =>
      math.max(0, CalendarDate.daysBetween(now, b.endDate) + 1);

  /// Những ngân sách được phép cộng hạn mức với nhau.
  ///
  /// Ngân sách tổng đã bao trùm mọi danh mục: cộng nó với ngân sách từng danh mục là đếm
  /// cùng một khoản chi hai lần. Có ngân sách tổng thì chỉ lấy nó. Ngân sách của danh mục
  /// cha cũng bao trùm ngân sách danh mục con theo đúng cách đó. Ngân sách "còn lại" thì cộng
  /// được: nó không chạm vào danh mục nào đã có ngân sách riêng.
  static List<Budget> summable(Iterable<Budget> budgets) {
    final list = budgets.toList();
    final overall =
        list.where((b) => b.isOverall && b.walletId == null).toList();
    if (overall.isNotEmpty) return overall;

    return [
      for (final b in list)
        if (!list.any((other) => _contains(other, b))) b,
    ];
  }

  /// Mọi khoản chi tính vào [inner] cũng đã tính vào [outer].
  static bool _contains(Budget outer, Budget inner) =>
      inner.categoryIds.isNotEmpty &&
      outer.categoryIds.isNotEmpty &&
      !outer.sharesScopeWith(inner) &&
      outer.currency == inner.currency &&
      (outer.walletId == null || outer.walletId == inner.walletId) &&
      inner.categoryIds.every(
        (id) => outer.includesCategory(id, parentId: inner.categoryParents[id]),
      );

  /// Nhóm ngân sách cùng loại kỳ đang chứa [anchor] — phần được tóm tắt ở thẻ vòng tròn.
  static List<Budget> headline(
    Iterable<Budget> budgets,
    BudgetPeriodType type,
    DateTime anchor,
  ) =>
      summable(budgets.where((b) => b.periodType == type && b.coversDate(anchor)));

  /// Bỏ các tuần đã qua và chưa tới khi xem lẫn mọi loại kỳ: một ngân sách tuần lặp lại
  /// chiếm năm dòng giống hệt nhau trong một tháng. Muốn xem đủ thì chọn bộ lọc "Tuần".
  static List<Budget> collapseWeeks(List<Budget> budgets, DateTime anchor) => budgets
      .where((b) => b.periodType != BudgetPeriodType.week || b.coversDate(anchor))
      .toList();

  /// Mức chi mỗi ngày để vừa hết hạn mức vào cuối kỳ tháng, cho một loại tiền.
  /// Null khi không có ngân sách tháng nào chứa hôm nay.
  static DailyAllowance? dailyAllowance(
    Iterable<Budget> budgets,
    String currency,
    DateTime now,
  ) {
    final month =
        headline(budgets.where((b) => b.currency == currency), BudgetPeriodType.month, now);
    if (month.isEmpty) return null;

    final remaining = month.fold<double>(0, (sum, b) => sum + b.remainingAmount);
    final days = daysLeft(month.first, now);

    return DailyAllowance(
      perDay: perDay(remaining, days, currency),
      remaining: remaining,
      daysLeft: days,
      currency: currency,
    );
  }

  /// Không làm tròn lên: gợi ý cao hơn thực tế một đồng thì cộng cả kỳ là vượt.
  static double perDay(double remaining, int days, String currency) {
    if (remaining <= 0) return 0;
    return currency == 'VND'
        ? (remaining / days).floorToDouble()
        : (remaining / days * 100).floorToDouble() / 100;
  }

  /// VND đứng đầu vì là tiền chính của app; theo bảng chữ cái thì USD chen lên trước.
  static List<String> sortCurrencies(Iterable<String> currencies) => currencies.toList()
    ..sort((a, b) {
      if (a == b) return 0;
      if (a == 'VND') return -1;
      if (b == 'VND') return 1;
      return a.compareTo(b);
    });

  /// Ngân sách sát nhất bị trừ bởi một khoản chi: của đúng danh mục, rồi tới danh mục cha,
  /// rồi tới "các danh mục còn lại", cuối cùng là ngân sách tổng.
  static Budget? affectedBy(
    Iterable<Budget> budgets, {
    required String categoryId,
    String? parentCategoryId,
    required String walletId,
    required String currency,
    required DateTime date,
  }) {
    int distance(Budget b) {
      if (b.isOverall) return 3;
      if (b.isRemaining) return 2;
      return b.categoryIds.contains(categoryId) ? 0 : 1;
    }

    final candidates = budgets
        .where((b) =>
            b.currency == currency &&
            (b.walletId == null || b.walletId == walletId) &&
            b.includesCategory(categoryId, parentId: parentCategoryId) &&
            b.coversDate(date))
        .toList()
      ..sort((a, b) => distance(a) - distance(b));
    return candidates.firstOrNull;
  }
}

class DailyAllowance {
  final double perDay;

  /// Âm nghĩa là đã vượt hạn mức tháng.
  final double remaining;
  final int daysLeft;
  final String currency;

  const DailyAllowance({
    required this.perDay,
    required this.remaining,
    required this.daysLeft,
    required this.currency,
  });

  bool get isOver => remaining < 0;
}
