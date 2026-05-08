using Api.Src.Domain.Interfaces.Repositories;
using Api.Src.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;
using BudgetTemplateEntity = Api.Src.Domain.Entities.BudgetTemplate;

namespace Api.Src.EntityFrameworkCore.Repositories;

public class BudgetTemplateRepository : IBudgetTemplateRepository
{
    private readonly AppDbContext _context;

    public BudgetTemplateRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<BudgetTemplateEntity?> GetByIdAsync(int id, CancellationToken ct = default)
    {
        return await _context.BudgetTemplates.FindAsync(new object[] { id }, ct);
    }

    public async Task<(IEnumerable<BudgetTemplateEntity> Budgets, int Total)> GetAllAsync(int page, int pageSize, string? search, CancellationToken ct = default)
    {
        var query = _context.BudgetTemplates.Where(b => !b.IsDeleted);

        if (!string.IsNullOrWhiteSpace(search))
        {
            var searchLower = search.ToLower();
            query = query.Where(b => b.Name.ToLower().Contains(searchLower));
        }
        
        var total = await query.CountAsync(ct);
        
        var budgets = await query
            .OrderByDescending(b => b.CreationTime)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync(ct);
        
        return (budgets, total);
    }

    public async Task<BudgetTemplateEntity> AddAsync(BudgetTemplateEntity budgetTemplate, CancellationToken ct = default)
    {
        var entry = await _context.BudgetTemplates.AddAsync(budgetTemplate, ct);
        return entry.Entity;
    }

    public Task UpdateAsync(BudgetTemplateEntity budgetTemplate, CancellationToken ct = default)
    {
        _context.BudgetTemplates.Update(budgetTemplate);
        return Task.CompletedTask;
    }

    public async Task DeleteAsync(int id, CancellationToken ct = default)
    {
        var budgetTemplate = await _context.BudgetTemplates.FindAsync(new object[] { id }, ct);
        if (budgetTemplate != null)
        {
            budgetTemplate.IsDeleted = true;
            budgetTemplate.DeletionTime = DateTime.UtcNow;
        }
    }
}