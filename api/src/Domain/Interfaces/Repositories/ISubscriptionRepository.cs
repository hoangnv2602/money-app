using SubscriptionEntity = Api.Src.Domain.Entities.Subscription;

namespace Api.Src.Domain.Interfaces.Repositories;

public interface ISubscriptionRepository
{
    Task<SubscriptionEntity?> GetByIdAsync(int id, CancellationToken ct = default);
    Task<SubscriptionEntity?> GetActiveByCustomerIdAsync(int customerId, CancellationToken ct = default);
    Task<IEnumerable<SubscriptionEntity>> GetByCustomerIdAsync(int customerId, CancellationToken ct = default);
    Task<(IEnumerable<SubscriptionEntity> Subscriptions, int Total)> GetAllAsync(int page, int pageSize, string? status, CancellationToken ct = default);
    Task<SubscriptionEntity> AddAsync(SubscriptionEntity subscription, CancellationToken ct = default);
    Task UpdateAsync(SubscriptionEntity subscription, CancellationToken ct = default);
    Task DeleteAsync(int id, CancellationToken ct = default);
}