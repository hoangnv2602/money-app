using DDD.Domain.Entities;

namespace DDD.Domain.Interfaces.Repositories;

public interface ISubscriptionPlanRepository
{
    Task<SubscriptionPlan?> GetByIdAsync(Guid id);
    Task<IEnumerable<SubscriptionPlan>> GetAllAsync();
    Task<IEnumerable<SubscriptionPlan>> GetActiveAsync();
    Task<SubscriptionPlan> AddAsync(SubscriptionPlan plan);
    Task UpdateAsync(SubscriptionPlan plan);
    Task DeleteAsync(Guid id);
}