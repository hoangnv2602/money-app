using DDD.Application.Contracts.Subscription;

namespace DDD.Application.Subscription;

public interface ISubscriptionService
{
    Task<List<SubscriptionPlanDto>> GetAllPlansAsync();
    Task<List<SubscriptionPlanDto>> GetActivePlansAsync();
    Task<SubscriptionPlanDto?> GetPlanByIdAsync(Guid id);
    Task<SubscriptionDto?> GetActiveSubscriptionAsync(Guid customerId);
    Task<SubscriptionPlanDto> CreatePlanAsync(CreateSubscriptionPlanRequest request);
    Task<SubscriptionPlanDto> UpdatePlanAsync(Guid id, UpdateSubscriptionPlanRequest request);
    Task DeletePlanAsync(Guid id);
    Task<SubscriptionDto> CreateSubscriptionAsync(CreateSubscriptionRequest request);
    Task<SubscriptionDto> CancelSubscriptionAsync(Guid id);
}
