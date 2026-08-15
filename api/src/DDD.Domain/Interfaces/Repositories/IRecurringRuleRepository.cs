using DDD.Domain.Entities;

namespace DDD.Domain.Interfaces.Repositories;

public interface IRecurringRuleRepository
{
    Task<RecurringRule?> GetByIdAsync(Guid id);
    Task<IEnumerable<RecurringRule>> GetByCustomerIdAsync(Guid customerId);
    Task<IEnumerable<RecurringRule>> GetActiveRulesDueAsync(DateTime asOfDate);
    Task<RecurringRule> AddAsync(RecurringRule rule);
    Task UpdateAsync(RecurringRule rule);
    Task DeleteAsync(Guid id);
}