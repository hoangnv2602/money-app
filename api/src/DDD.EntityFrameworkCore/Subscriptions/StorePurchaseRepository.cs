using DDD.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;

namespace DDD.Subscriptions;

public class StorePurchaseRepository : IStorePurchaseRepository
{
    private readonly AppDbContext _context;

    public StorePurchaseRepository(AppDbContext context)
    {
        _context = context;
    }

    public Task<StorePurchase?> GetByTokenAsync(string purchaseToken) =>
        _context.StorePurchases
            .Include(p => p.Subscription).ThenInclude(s => s!.SubscriptionPlan)
            .FirstOrDefaultAsync(p => p.PurchaseToken == purchaseToken);

    public Task<List<StorePurchase>> GetDueAsync(DateTime now, int take, CancellationToken cancellationToken = default) =>
        _context.StorePurchases
            .Include(p => p.Subscription).ThenInclude(s => s!.SubscriptionPlan)
            .Where(p => p.NextCheckAt != null && p.NextCheckAt <= now)
            .OrderBy(p => p.NextCheckAt)
            .Take(take)
            .ToListAsync(cancellationToken);

    public async Task SaveAsync(StorePurchase purchase)
    {
        // Id sinh sẵn trong code, nên EF sẽ coi bản ghi mới nối vào là bản ghi cũ nếu không nói rõ.
        if (purchase.Subscription is { } period && _context.Entry(period).State == EntityState.Detached)
            _context.Subscriptions.Add(period);
        if (_context.Entry(purchase).State == EntityState.Detached)
            _context.StorePurchases.Add(purchase);
        await _context.SaveChangesAsync();
    }
}
