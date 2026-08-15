using DDD.Application.Contracts.Budget;

namespace DDD.Application.Budget;

public interface IBudgetService
{
    Task<List<BudgetDto>> GetByBookIdAsync(Guid bookId);
    Task<List<BudgetDto>> GetByMonthYearAsync(Guid bookId, int month, int year);
    Task<BudgetDto?> GetByIdAsync(Guid id);
    Task<BudgetDto> CreateAsync(CreateBudgetRequest request);
    Task<BudgetDto> UpdateAsync(Guid id, UpdateBudgetRequest request);
    Task DeleteAsync(Guid id);
}
