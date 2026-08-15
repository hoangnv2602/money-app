using DDD.Domain.Interfaces.Repositories;
using DDD.Application.Contracts.Payment;

namespace DDD.Application.Payment;

public class PaymentService : IPaymentService
{
    private readonly ISubscriptionPlanRepository _planRepository;

    public PaymentService(ISubscriptionPlanRepository planRepository)
    {
        _planRepository = planRepository;
    }

    public async Task<PaymentIntentDto> CreatePaymentIntentAsync(CreatePaymentIntentRequest request)
    {
        var plan = await _planRepository.GetByIdAsync(request.SubscriptionPlanId);
        if (plan == null)
            throw new InvalidOperationException("Subscription plan not found");

        return new PaymentIntentDto
        {
            ClientSecret = $"pi_{Guid.NewGuid()}_secret_{Guid.NewGuid()}",
            PaymentIntentId = $"pi_{Guid.NewGuid()}",
            Amount = plan.DiscountedPrice ?? plan.Price,
            Currency = "usd"
        };
    }
}