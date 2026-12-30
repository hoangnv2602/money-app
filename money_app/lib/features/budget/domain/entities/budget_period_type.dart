/// Loại kỳ áp dụng ngân sách. Trùng số với `BudgetPeriodType` bên
/// `api/src/DDD.Domain.Shared/Budgets/` — chỉ được thêm giá trị mới, không đổi số cũ.
enum BudgetPeriodType {
  /// 7 ngày, từ thứ Hai tới Chủ nhật (ISO).
  week(1),

  /// Một tháng dương lịch, từ ngày 1 tới ngày cuối tháng.
  month(2),

  /// Một quý dương lịch (3 tháng).
  quarter(3),

  /// Một năm dương lịch, từ 1/1 tới 31/12.
  year(4),

  /// Khoảng ngày do người dùng tự chọn.
  custom(5);

  final int value;
  const BudgetPeriodType(this.value);

  static BudgetPeriodType fromValue(int? value) => BudgetPeriodType.values.firstWhere(
        (t) => t.value == value,
        orElse: () => BudgetPeriodType.month,
      );
}
