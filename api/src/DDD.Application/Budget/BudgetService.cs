using DDD.Domain.Interfaces.Repositories;
using DDD.Application.Contracts.Budget;

namespace DDD.Application.Budget;

public class BudgetService
{
    private readonly IBudgetRepository _budgetRepository;

    public BudgetService(IBudgetRepository budgetRepository)
    {
        _budgetRepository = budgetRepository;
    }

    public async Task<List<BudgetDto>> GetByBookIdAsync(Guid bookId)
    {
        var budgets = await _budgetRepository.GetByBookIdAsync(bookId);
        return budgets.Select(MapBudgetToDto).ToList();
    }

    public async Task<List<BudgetDto>> GetByMonthYearAsync(Guid bookId, int month, int year)
    {
        var budgets = await _budgetRepository.GetByMonthYearAsync(bookId, month, year);
        return budgets.Select(MapBudgetToDto).ToList();
    }

    public async Task<BudgetDto?> GetByIdAsync(Guid id)
    {
        var budget = await _budgetRepository.GetByIdAsync(id);
        return budget == null ? null : MapBudgetToDto(budget);
    }

    public async Task<BudgetDto> CreateAsync(CreateBudgetRequest request)
    {
        var budget = new Domain.Entities.Budget
        {
            BookId = request.BookId,
            Name = request.Name,
            Amount = request.Amount,
            SpentAmount = 0,
            Month = request.Month,
            Year = request.Year,
            CategoryId = request.CategoryId,
            IsActive = true
        };

        await _budgetRepository.AddAsync(budget);
        return MapBudgetToDto(budget);
    }

    public async Task<BudgetDto> UpdateAsync(Guid id, UpdateBudgetRequest request)
    {
        var budget = await _budgetRepository.GetByIdAsync(id);
        if (budget == null) throw new InvalidOperationException("Budget not found");

        if (request.Name != null) budget.Name = request.Name;
        if (request.Amount.HasValue) budget.Amount = request.Amount.Value;
        if (request.CategoryId.HasValue) budget.CategoryId = request.CategoryId;
        if (request.IsActive.HasValue) budget.IsActive = request.IsActive.Value;

        await _budgetRepository.UpdateAsync(budget);
        return MapBudgetToDto(budget);
    }

    public async Task DeleteAsync(Guid id)
    {
        await _budgetRepository.DeleteAsync(id);
    }

    private static BudgetDto MapBudgetToDto(Domain.Entities.Budget budget)
    {
        return new BudgetDto
        {
            Id = budget.Id,
            BookId = budget.BookId,
            Name = budget.Name,
            Amount = budget.Amount,
            SpentAmount = budget.SpentAmount,
            Month = budget.Month,
            Year = budget.Year,
            CategoryId = budget.CategoryId,
            CategoryName = budget.Category?.Name,
            IsActive = budget.IsActive,
            CreatedAt = budget.CreatedAt
        };
    }
}