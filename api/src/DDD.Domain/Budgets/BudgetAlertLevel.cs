namespace DDD.Budgets;

/// <summary>Mức đã cảnh báo của một ngân sách. Lưu dạng int, chỉ được thêm giá trị mới.</summary>
public enum BudgetAlertLevel
{
    None = 0,

    /// <summary>Đã dùng từ <see cref="Budget.NearLimitPercent"/>% hạn mức.</summary>
    NearLimit = 1,

    /// <summary>Đã chi quá hạn mức.</summary>
    Exceeded = 2
}
