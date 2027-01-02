namespace DDD.Subscriptions;

public class SubscriptionPlanDto
{
    public Guid Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public string PlanType { get; set; } = string.Empty;
    public string Category { get; set; } = string.Empty;
    public decimal Price { get; set; }
    public decimal? DiscountedPrice { get; set; }
    public int DurationDays { get; set; }
    public bool IsActive { get; set; }
    public int SortOrder { get; set; }

    /// <summary>Số thiết bị được đăng nhập cùng lúc với gói này.</summary>
    public int MaxDevices { get; set; }

    /// <summary>Mã gói trong Play Console. Null là không mua được trong app Android.</summary>
    public string? GooglePlayProductId { get; set; }
}
