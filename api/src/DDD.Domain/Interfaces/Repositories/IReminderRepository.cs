using DDD.Domain.Entities;

namespace DDD.Domain.Interfaces.Repositories;

public interface IReminderRepository
{
    Task<Reminder?> GetByIdAsync(Guid id);
    Task<IEnumerable<Reminder>> GetByCustomerIdAsync(Guid customerId);
    Task<IEnumerable<Reminder>> GetPendingAsync(DateTime asOfDate);
    Task<Reminder> AddAsync(Reminder reminder);
    Task UpdateAsync(Reminder reminder);
    Task DeleteAsync(Guid id);
    Task MarkAsSentAsync(Guid id);
}