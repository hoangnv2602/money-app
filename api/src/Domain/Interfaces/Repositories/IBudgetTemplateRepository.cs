using BudgetTemplateEntity = Api.Src.Domain.Entities.BudgetTemplate;

namespace Api.Src.Domain.Interfaces.Repositories;

public interface IBudgetTemplateRepository
{
    Task<BudgetTemplateEntity?> GetByIdAsync(int id, CancellationToken ct = default);
    Task<(IEnumerable<BudgetTemplateEntity> Budgets, int Total)> GetAllAsync(int page, int pageSize, string? search, CancellationToken ct = default);
    Task<BudgetTemplateEntity> AddAsync(BudgetTemplateEntity budgetTemplate, CancellationToken ct = default);
    Task UpdateAsync(BudgetTemplateEntity budgetTemplate, CancellationToken ct = default);
    Task DeleteAsync(int id, CancellationToken ct = default);
}