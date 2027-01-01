using DDD.Localization;

namespace DDD.Budgets;

/// <summary>
/// Loại kỳ áp dụng ngân sách. Lưu xuống DB dưới dạng int nên giá trị số là hợp đồng với
/// client — chỉ được thêm giá trị mới, không đổi số của giá trị cũ.
/// </summary>
public enum BudgetPeriodType
{
    /// <summary>7 ngày, từ thứ Hai tới Chủ nhật (ISO), không theo cài đặt "ngày đầu tuần" hiển thị.</summary>
    Week = 1,

    /// <summary>Một tháng dương lịch, từ ngày 1 tới ngày cuối tháng.</summary>
    Month = 2,

    /// <summary>Một quý dương lịch (3 tháng): T1-T3, T4-T6, T7-T9, T10-T12.</summary>
    Quarter = 3,

    /// <summary>Một năm dương lịch, từ 1/1 tới 31/12.</summary>
    Year = 4,

    /// <summary>Khoảng ngày do người dùng tự chọn, không theo lịch cố định.</summary>
    Custom = 5,
}

public static class BudgetPeriodTypeExtensions
{
    public static string DisplayName(this BudgetPeriodType type) => type switch
    {
        BudgetPeriodType.Week => Lang.Pick("Tuần", "Week"),
        BudgetPeriodType.Month => Lang.Pick("Tháng", "Month"),
        BudgetPeriodType.Quarter => Lang.Pick("Quý", "Quarter"),
        BudgetPeriodType.Year => Lang.Pick("Năm", "Year"),
        BudgetPeriodType.Custom => Lang.Pick("Tuỳ chỉnh", "Custom"),
        _ => Lang.Pick("Khác", "Other")
    };
}
