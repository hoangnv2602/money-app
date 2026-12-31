namespace DDD.Events;

public interface IEventRepository
{
    Task<Event?> GetByIdAsync(Guid id);
    Task<IReadOnlyList<Event>> GetByCustomerIdAsync(Guid customerId);
    Task AddAsync(Event entity);
    Task UpdateAsync(Event entity);

    /// <summary>Xoá sự kiện và gỡ nó khỏi các giao dịch; giao dịch vẫn còn nguyên.</summary>
    Task DeleteAsync(Guid id);
}
