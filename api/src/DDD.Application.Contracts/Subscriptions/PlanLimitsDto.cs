namespace DDD.Subscriptions;

/// <summary>Hạn mức của người đang đăng nhập, để client báo trước thay vì đợi API từ chối.</summary>
public class PlanLimitsDto
{
    public bool IsPremium { get; set; }

    /// <summary>Null = không giới hạn. Không tính ví người khác chia sẻ.</summary>
    public int? MaxWallets { get; set; }

    public bool CanCreateExpenseCategory { get; set; }
}
