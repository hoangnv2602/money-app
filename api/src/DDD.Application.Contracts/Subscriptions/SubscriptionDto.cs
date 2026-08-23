namespace DDD.Subscriptions;

public class SubscriptionDto
{
    public Guid Id { get; set; }
    public Guid CustomerId { get; set; }
    public Guid SubscriptionPlanId { get; set; }
    public string PlanName { get; set; } = string.Empty;

    /// <summary>Sao chép từ gói — để client biết gói này là "App" hay "BankLinking" mà
    /// không cần hỏi lại API gói.</summary>
    public string PlanCategory { get; set; } = string.Empty;
    public DateTime StartDate { get; set; }
    public DateTime EndDate { get; set; }
    public decimal Amount { get; set; }
    public string PaymentMethod { get; set; } = string.Empty;
    public string? PaymentId { get; set; }
    public string Status { get; set; } = string.Empty;
}
