namespace DDD.Application.Contracts.Subscription;

public class SubscriptionPlanDto
{
    public Guid Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public string PlanType { get; set; } = string.Empty;
    public decimal Price { get; set; }
    public decimal? DiscountedPrice { get; set; }
    public int DurationDays { get; set; }
    public bool IsActive { get; set; }
    public int SortOrder { get; set; }
}

public class SubscriptionDto
{
    public Guid Id { get; set; }
    public Guid CustomerId { get; set; }
    public Guid SubscriptionPlanId { get; set; }
    public string PlanName { get; set; } = string.Empty;
    public DateTime StartDate { get; set; }
    public DateTime EndDate { get; set; }
    public decimal Amount { get; set; }
    public string PaymentMethod { get; set; } = string.Empty;
    public string? PaymentId { get; set; }
    public string Status { get; set; } = string.Empty;
}

/// <summary>Đăng ký gói cho chính người đang đăng nhập; customerId lấy từ token.</summary>
public class SubscribeRequest
{
    public Guid SubscriptionPlanId { get; set; }
    public string PaymentMethod { get; set; } = "Stripe";
    public string? PaymentId { get; set; }
}

public class CreateSubscriptionRequest
{
    public Guid CustomerId { get; set; }
    public Guid SubscriptionPlanId { get; set; }
    public string PaymentMethod { get; set; } = "Stripe";
    public string? PaymentId { get; set; }
}

public class CreateSubscriptionPlanRequest
{
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public string PlanType { get; set; } = "Monthly";
    public decimal Price { get; set; }
    public decimal? DiscountedPrice { get; set; }
    public int DurationDays { get; set; } = 30;
    public int SortOrder { get; set; } = 0;
}

public class UpdateSubscriptionPlanRequest
{
    public string? Name { get; set; }
    public string? Description { get; set; }
    public string? PlanType { get; set; }
    public decimal? Price { get; set; }
    public decimal? DiscountedPrice { get; set; }
    public int? DurationDays { get; set; }
    public bool? IsActive { get; set; }
    public int? SortOrder { get; set; }
}