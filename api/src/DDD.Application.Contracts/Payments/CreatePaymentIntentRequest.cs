namespace DDD.Payments;

public class CreatePaymentIntentRequest
{
    public Guid CustomerId { get; set; }
    public Guid SubscriptionPlanId { get; set; }
}
