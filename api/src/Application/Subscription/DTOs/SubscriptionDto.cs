namespace Api.Src.Application.Subscription.DTOs;

public class SubscriptionDto
{
    public int Id { get; set; }
    public int CustomerId { get; set; }
    public string CustomerName { get; set; } = string.Empty;
    public string CustomerEmail { get; set; } = string.Empty;
    public string PlanType { get; set; } = "MONTHLY";
    public string Status { get; set; } = "PENDING";
    public DateTime StartDate { get; set; }
    public DateTime EndDate { get; set; }
    public decimal Amount { get; set; }
    public string? PaymentMethod { get; set; }
    public string? PaymentProvider { get; set; }
    public string? PaymentTransactionId { get; set; }
    public bool AutoRenew { get; set; }
    public DateTime CreationTime { get; set; }
}
