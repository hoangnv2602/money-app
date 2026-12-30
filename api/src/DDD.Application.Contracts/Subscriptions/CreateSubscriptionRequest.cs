namespace DDD.Subscriptions;

public class CreateSubscriptionRequest
{
    public Guid CustomerId { get; set; }
    public Guid SubscriptionPlanId { get; set; }
    public string PaymentMethod { get; set; } = "Stripe";
    public string? PaymentId { get; set; }
}
