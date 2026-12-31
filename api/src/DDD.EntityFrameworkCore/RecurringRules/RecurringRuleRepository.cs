using DDD.Categories;
using DDD.Customers;
using DDD.EntityFrameworkCore;
using DDD.Wallets;
using Microsoft.EntityFrameworkCore;

namespace DDD.RecurringRules;

public class RecurringRuleRepository : IRecurringRuleRepository
{
    private readonly AppDbContext _context;

    public RecurringRuleRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<RecurringRule?> GetByIdAsync(Guid id)
    {
        return await _context.RecurringRules
            .Include(r => r.Category)
            .Include(r => r.Wallet)
            .FirstOrDefaultAsync(r => r.Id == id);
    }

    public async Task<IEnumerable<RecurringRule>> GetByCustomerIdAsync(Guid customerId)
    {
        return await _context.RecurringRules
            .Where(r => r.CustomerId == customerId)
            .Include(r => r.Category)
            .Include(r => r.Wallet)
            .OrderBy(r => r.NextRunDate)
            .ToListAsync();
    }

    public async Task<IEnumerable<RecurringRule>> GetActiveRulesDueAsync(DateTime asOfDate)
    {
        return await _context.RecurringRules
            .Where(r => r.IsActive && !r.IsBill && r.NextRunDate <= asOfDate)
            .Include(r => r.Customer)
            .Include(r => r.Category)
            .ToListAsync();
    }

    public async Task<IEnumerable<RecurringRule>> GetUpcomingUnnotifiedAsync(DateTime horizon)
    {
        return await _context.RecurringRules
            .Where(r => r.IsActive && r.NextRunDate <= horizon &&
                (r.LastNotifiedAt == null || r.LastNotifiedAt < r.NextRunDate))
            .Include(r => r.Customer)
            .ToListAsync();
    }

    public async Task<RecurringRule> AddAsync(RecurringRule rule)
    {
        _context.RecurringRules.Add(rule);
        await _context.SaveChangesAsync();
        return rule;
    }

    public async Task UpdateAsync(RecurringRule rule)
    {
        rule.UpdatedAt = DateTime.UtcNow;
        _context.RecurringRules.Update(rule);
        await _context.SaveChangesAsync();
    }

    public async Task DeleteAsync(Guid id)
    {
        var rule = await _context.RecurringRules.FindAsync(id);
        if (rule != null)
        {
            _context.RecurringRules.Remove(rule);
            await _context.SaveChangesAsync();
        }
    }
}
