namespace DDD.Domain.Entities;

/// <summary>Trạng thái mục tiêu tiết kiệm. Lưu dạng int — chỉ được thêm giá trị mới.</summary>
public enum GoalStatus
{
    InProgress = 1,
    Completed = 2,
    Expired = 3,
    Cancelled = 4
}
