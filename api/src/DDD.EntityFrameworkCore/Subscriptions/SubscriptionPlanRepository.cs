using DDD.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;

namespace DDD.Subscriptions;

public class SubscriptionPlanRepository : ISubscriptionPlanRepository
{
    private readonly AppDbContext _context;

    public SubscriptionPlanRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<SubscriptionPlan?> GetByIdAsync(Guid id)
    {
        return await _context.SubscriptionPlans
            .Include(sp => sp.Subscriptions)
            .FirstOrDefaultAsync(sp => sp.Id == id);
    }

    public async Task<IEnumerable<SubscriptionPlan>> GetAllAsync(string? category = null)
    {
        var query = _context.SubscriptionPlans.AsQueryable();

        if (category != null) query = query.Where(sp => sp.Category == category);

        return await query.OrderBy(sp => sp.SortOrder).ToListAsync();
    }

    public async Task<IEnumerable<SubscriptionPlan>> GetActiveAsync(string? category = null)
    {
        var query = _context.SubscriptionPlans.Where(sp => sp.IsActive);

        if (category != null) query = query.Where(sp => sp.Category == category);

        return await query.OrderBy(sp => sp.SortOrder).ToListAsync();
    }

    public Task<SubscriptionPlan?> GetByGooglePlayProductIdAsync(string productId) =>
        _context.SubscriptionPlans.FirstOrDefaultAsync(sp => sp.GooglePlayProductId == productId);

    public async Task<SubscriptionPlan> AddAsync(SubscriptionPlan plan)
    {
        _context.SubscriptionPlans.Add(plan);
        await _context.SaveChangesAsync();
        return plan;
    }

    public async Task UpdateAsync(SubscriptionPlan plan)
    {
        _context.SubscriptionPlans.Update(plan);
        await _context.SaveChangesAsync();
    }

    public async Task<bool> IsUsedAsync(Guid id) =>
        await _context.Subscriptions.AnyAsync(s => s.SubscriptionPlanId == id) ||
        await _context.TransferOrders.AnyAsync(o => o.SubscriptionPlanId == id);

    public async Task DeleteAsync(Guid id)
    {
        var plan = await GetByIdAsync(id);
        if (plan != null)
        {
            _context.SubscriptionPlans.Remove(plan);
            await _context.SaveChangesAsync();
        }
    }
}
