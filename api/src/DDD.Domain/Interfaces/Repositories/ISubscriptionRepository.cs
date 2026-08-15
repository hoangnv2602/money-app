using DDD.Domain.Entities;

namespace DDD.Domain.Interfaces.Repositories;

public interface ISubscriptionRepository
{
    Task<Subscription?> GetByIdAsync(Guid id);
    Task<Subscription?> GetByCustomerIdAsync(Guid customerId);
    Task<Subscription?> GetActiveByCustomerIdAsync(Guid customerId);
    Task<IEnumerable<Subscription>> GetAllAsync();
    Task<Subscription> AddAsync(Subscription subscription);
    Task UpdateAsync(Subscription subscription);
    Task DeleteAsync(Guid id);
}