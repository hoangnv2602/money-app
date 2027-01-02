namespace DDD.Subscriptions;

public class UpdateSubscriptionPlanRequest
{
    public string? Name { get; set; }
    public string? Description { get; set; }
    public string? PlanType { get; set; }
    public string? Category { get; set; }
    public decimal? Price { get; set; }

    /// <summary>Null là không đổi, 0 là bỏ khuyến mãi.</summary>
    public decimal? DiscountedPrice { get; set; }
    public int? DurationDays { get; set; }
    public bool? IsActive { get; set; }
    public int? SortOrder { get; set; }

    /// <summary>Số thiết bị được đăng nhập cùng lúc với gói này.</summary>
    public int? MaxDevices { get; set; }

    /// <summary>Mã gói trong Play Console. Null là không đổi, rỗng là thôi bán trong app Android.</summary>
    public string? GooglePlayProductId { get; set; }
}
