namespace DDD.Domain.Entities;

/// <summary>
/// Loại nhắc nhở. Quyết định <see cref="Reminder.RelatedId"/> đang trỏ tới bảng nào.
/// Lưu dạng int — chỉ được thêm giá trị mới.
/// </summary>
public enum ReminderType
{
    /// <summary>RelatedId là BudgetId.</summary>
    Budget = 1,

    /// <summary>Nhắc thanh toán hoá đơn, RelatedId có thể để trống.</summary>
    Bill = 2,

    /// <summary>RelatedId là GoalId.</summary>
    Goal = 3,

    /// <summary>RelatedId là RecurringRuleId.</summary>
    Recurring = 4,

    /// <summary>Người dùng tự đặt, không gắn với bản ghi nào.</summary>
    Custom = 5
}
