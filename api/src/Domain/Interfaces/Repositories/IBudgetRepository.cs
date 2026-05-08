using Api.Src.Domain.Interfaces.Repositories;
using BudgetEntity = Api.Src.Domain.Entities.Budget;

namespace Api.Src.Domain.Interfaces.Repositories;

public interface IBudgetRepository
{
    Task<BudgetEntity?> GetByIdAsync(int id, CancellationToken ct = default);
    Task<BudgetEntity?> GetByCustomerAndCategoryAsync(int customerId, int categoryId, string periodType, CancellationToken ct = default);
    Task<IEnumerable<BudgetEntity>> GetByCustomerIdAsync(int customerId, CancellationToken ct = default);
    Task<IEnumerable<BudgetEntity>> GetActiveByCustomerIdAsync(int customerId, CancellationToken ct = default);
    Task<(IEnumerable<BudgetEntity> Budgets, int Total)> GetAllAsync(int page, int pageSize, string? search, CancellationToken ct = default);
    Task<BudgetEntity> AddAsync(BudgetEntity budget, CancellationToken ct = default);
    Task UpdateAsync(BudgetEntity budget, CancellationToken ct = default);
    Task DeleteAsync(int id, CancellationToken ct = default);
    Task UpdateSpentAsync(int budgetId, decimal spentAmount, CancellationToken ct = default);
    Task ResetAlertSentAsync(int budgetId, CancellationToken ct = default);
}