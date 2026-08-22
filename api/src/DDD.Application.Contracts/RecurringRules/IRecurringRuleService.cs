using DDD.Transactions;

namespace DDD.RecurringRules;

public interface IRecurringRuleService
{
    Task<List<RecurringRuleDto>> GetByCustomerIdAsync(Guid customerId);
    Task<RecurringRuleDto?> GetByIdAsync(Guid id);
    Task<RecurringRuleDto> CreateAsync(Guid customerId, CreateRecurringRuleRequest request);
    Task<RecurringRuleDto> UpdateAsync(Guid id, UpdateRecurringRuleRequest request);
    Task DeleteAsync(Guid id);
    Task<List<TransactionDto>> ProcessDueRulesAsync();
}
