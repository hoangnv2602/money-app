using DDD.Customers;
using DDD.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;

namespace DDD.Subscriptions;

public class SubscriptionRepository : ISubscriptionRepository
{
    private readonly AppDbContext _context;

    public SubscriptionRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<Subscription?> GetByIdAsync(Guid id)
    {
        return await _context.Subscriptions
            .Include(s => s.Customer)
            .Include(s => s.SubscriptionPlan)
            .FirstOrDefaultAsync(s => s.Id == id);
    }

    public async Task<Subscription?> GetByCustomerIdAsync(Guid customerId)
    {
        return await _context.Subscriptions
            .Include(s => s.SubscriptionPlan)
            .FirstOrDefaultAsync(s => s.CustomerId == customerId);
    }

    public async Task<Subscription?> GetActiveByCustomerIdAsync(Guid customerId, string category)
    {
        // Gói cũ hết hạn vẫn mang Status "Active"; không lấy gói hạn xa nhất thì người vừa gia hạn
        // có thể bị coi là chưa có gói.
        return await _context.Subscriptions
            .Include(s => s.SubscriptionPlan)
            .OrderByDescending(s => s.EndDate)
            .FirstOrDefaultAsync(s =>
                s.CustomerId == customerId &&
                s.Status == "Active" &&
                s.SubscriptionPlan!.Category == category);
    }

    public async Task<IEnumerable<Subscription>> GetAllAsync()
    {
        return await _context.Subscriptions
            .Include(s => s.Customer)
            .Include(s => s.SubscriptionPlan)
            .ToListAsync();
    }

    public async Task<Subscription> AddAsync(Subscription subscription)
    {
        _context.Subscriptions.Add(subscription);
        await _context.SaveChangesAsync();
        return subscription;
    }

    public async Task UpdateAsync(Subscription subscription)
    {
        _context.Subscriptions.Update(subscription);
        await _context.SaveChangesAsync();
    }

    public async Task DeleteAsync(Guid id)
    {
        var subscription = await GetByIdAsync(id);
        if (subscription != null)
        {
            _context.Subscriptions.Remove(subscription);
            await _context.SaveChangesAsync();
        }
    }
}
