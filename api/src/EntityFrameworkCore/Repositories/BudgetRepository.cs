using Api.Src.Domain.Interfaces.Repositories;
using Api.Src.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;
using BudgetEntity = Api.Src.Domain.Entities.Budget;

namespace Api.Src.EntityFrameworkCore.Repositories;

public class BudgetRepository : IBudgetRepository
{
    private readonly AppDbContext _context;

    public BudgetRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<BudgetEntity?> GetByIdAsync(int id, CancellationToken ct = default)
    {
        return await _context.Budgets
            .Include(b => b.Customer)
            .Include(b => b.Category)
            .ThenInclude(c => c.CategoryGroup)
            .FirstOrDefaultAsync(b => b.Id == id, ct);
    }

    public async Task<BudgetEntity?> GetByCustomerAndCategoryAsync(int customerId, int categoryId, string periodType, CancellationToken ct = default)
    {
        return await _context.Budgets
            .Where(b => b.CustomerId == customerId 
                && b.CategoryId == categoryId 
                && b.PeriodType == periodType
                && !b.IsDeleted
                && b.IsActive)
            .FirstOrDefaultAsync(ct);
    }

    public async Task<IEnumerable<BudgetEntity>> GetByCustomerIdAsync(int customerId, CancellationToken ct = default)
    {
        return await _context.Budgets
            .Where(b => b.CustomerId == customerId && !b.IsDeleted)
            .Include(b => b.Category)
            .ThenInclude(c => c.CategoryGroup)
            .OrderBy(b => b.Category.CategoryGroupId)
            .ThenBy(b => b.Category.DisplayOrder)
            .ToListAsync(ct);
    }

    public async Task<IEnumerable<BudgetEntity>> GetActiveByCustomerIdAsync(int customerId, CancellationToken ct = default)
    {
        var now = DateTime.UtcNow;
        return await _context.Budgets
            .Where(b => b.CustomerId == customerId 
                && !b.IsDeleted 
                && b.IsActive
                && b.PeriodStart <= now 
                && b.PeriodEnd >= now)
            .Include(b => b.Category)
            .ThenInclude(c => c.CategoryGroup)
            .ToListAsync(ct);
    }

    public async Task<(IEnumerable<BudgetEntity> Budgets, int Total)> GetAllAsync(int page, int pageSize, string? search, CancellationToken ct = default)
    {
        var query = _context.Budgets
            .Include(b => b.Customer)
            .Include(b => b.Category)
            .ThenInclude(c => c.CategoryGroup)
            .Where(b => !b.IsDeleted);

        if (!string.IsNullOrWhiteSpace(search))
        {
            var searchLower = search.ToLower();
            query = query.Where(b => 
                b.Customer.FullName.ToLower().Contains(searchLower) ||
                b.Customer.Email.ToLower().Contains(searchLower) ||
                b.Category.Name.ToLower().Contains(searchLower));
        }
        
        var total = await query.CountAsync(ct);
        
        var budgets = await query
            .OrderByDescending(b => b.CreationTime)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync(ct);
        
        return (budgets, total);
    }

    public async Task<BudgetEntity> AddAsync(BudgetEntity budget, CancellationToken ct = default)
    {
        var entry = await _context.Budgets.AddAsync(budget, ct);
        return entry.Entity;
    }

    public Task UpdateAsync(BudgetEntity budget, CancellationToken ct = default)
    {
        _context.Budgets.Update(budget);
        return Task.CompletedTask;
    }

    public async Task DeleteAsync(int id, CancellationToken ct = default)
    {
        var budget = await _context.Budgets.FindAsync(new object[] { id }, ct);
        if (budget != null)
        {
            budget.IsDeleted = true;
            budget.DeletionTime = DateTime.UtcNow;
        }
    }

    public async Task UpdateSpentAsync(int budgetId, decimal spentAmount, CancellationToken ct = default)
    {
        var budget = await _context.Budgets.FindAsync(new object[] { budgetId }, ct);
        if (budget != null)
        {
            budget.Spent = spentAmount;
        }
    }

    public async Task ResetAlertSentAsync(int budgetId, CancellationToken ct = default)
    {
        var budget = await _context.Budgets.FindAsync(new object[] { budgetId }, ct);
        if (budget != null)
        {
            budget.IsAlertSent = false;
        }
    }
}