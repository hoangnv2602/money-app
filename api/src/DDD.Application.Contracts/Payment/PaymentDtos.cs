namespace DDD.Application.Contracts.Payment;

public class CreatePaymentIntentRequest
{
    public Guid CustomerId { get; set; }
    public Guid SubscriptionPlanId { get; set; }
}

public class PaymentIntentDto
{
    public string ClientSecret { get; set; } = string.Empty;
    public string PaymentIntentId { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public string Currency { get; set; } = "usd";
}