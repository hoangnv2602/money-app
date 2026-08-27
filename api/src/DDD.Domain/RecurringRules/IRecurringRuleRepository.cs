namespace DDD.RecurringRules;

public interface IRecurringRuleRepository
{
    Task<RecurringRule?> GetByIdAsync(Guid id);
    Task<IEnumerable<RecurringRule>> GetByCustomerIdAsync(Guid customerId);
    Task<IEnumerable<RecurringRule>> GetActiveRulesDueAsync(DateTime asOfDate);
    Task<IEnumerable<RecurringRule>> GetUpcomingUnnotifiedAsync(DateTime horizon);
    Task<RecurringRule> AddAsync(RecurringRule rule);
    Task UpdateAsync(RecurringRule rule);
    Task DeleteAsync(Guid id);
}
