namespace DDD.Wallets;

/// <summary>
/// Trạng thái mục tiêu tiết kiệm của một ví — suy ra từ số dư/hạn chót, không lưu
/// riêng. Lưu dạng int — chỉ được thêm giá trị mới.
/// </summary>
public enum GoalStatus
{
    InProgress = 1,
    Completed = 2,
    Expired = 3
}
