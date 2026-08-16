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
    /// <summary>
    /// Đăng ký gói cho người đang đăng nhập. Không nhận customerId từ client — ai gọi thì
    /// gói thuộc về người đó.
    /// </summary>
    Task<SubscriptionDto> SubscribeAsync(Guid customerId, SubscribeRequest request);

    Task<SubscriptionDto> CreateSubscriptionAsync(CreateSubscriptionRequest request);
    Task<SubscriptionDto> CancelSubscriptionAsync(Guid id);
}
