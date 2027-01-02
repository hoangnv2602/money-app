namespace DDD.Subscriptions;

public class CreateSubscriptionPlanRequest
{
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public string PlanType { get; set; } = "Monthly";

    /// <summary>"App" (mặc định) hoặc "BankLinking" — xem <see cref="SubscriptionPlan.Category"/>.</summary>
    public string Category { get; set; } = SubscriptionPlanCategories.App;
    public decimal Price { get; set; }
    public decimal? DiscountedPrice { get; set; }
    public int DurationDays { get; set; } = 30;
    public int SortOrder { get; set; } = 0;

    /// <summary>Số thiết bị được đăng nhập cùng lúc với gói này.</summary>
    public int MaxDevices { get; set; } = 5;

    /// <summary>Mã gói trong Play Console. Để trống là không bán trong app Android.</summary>
    public string? GooglePlayProductId { get; set; }
}
