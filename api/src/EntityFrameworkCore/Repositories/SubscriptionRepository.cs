using Api.Src.Domain.Interfaces.Repositories;
using Api.Src.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;
using SubscriptionEntity = Api.Src.Domain.Entities.Subscription;

namespace Api.Src.EntityFrameworkCore.Repositories;

public class SubscriptionRepository : ISubscriptionRepository
{
    private readonly AppDbContext _context;

    public SubscriptionRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<SubscriptionEntity?> GetByIdAsync(int id, CancellationToken ct = default)
    {
        return await _context.Subscriptions
            .Include(s => s.Customer)
            .FirstOrDefaultAsync(s => s.Id == id && !s.IsDeleted, ct);
    }

    public async Task<SubscriptionEntity?> GetActiveByCustomerIdAsync(int customerId, CancellationToken ct = default)
    {
        return await _context.Subscriptions
            .Where(s => s.CustomerId == customerId && !s.IsDeleted && s.Status == "ACTIVE")
            .OrderByDescending(s => s.EndDate)
            .FirstOrDefaultAsync(ct);
    }

    public async Task<IEnumerable<SubscriptionEntity>> GetByCustomerIdAsync(int customerId, CancellationToken ct = default)
    {
        return await _context.Subscriptions
            .Where(s => s.CustomerId == customerId && !s.IsDeleted)
            .OrderByDescending(s => s.CreationTime)
            .ToListAsync(ct);
    }

    public async Task<(IEnumerable<SubscriptionEntity> Subscriptions, int Total)> GetAllAsync(
        int page, int pageSize, string? status, CancellationToken ct = default)
    {
        var query = _context.Subscriptions
            .Include(s => s.Customer)
            .Where(s => !s.IsDeleted);

        if (!string.IsNullOrWhiteSpace(status))
            query = query.Where(s => s.Status == status);
        
        var total = await query.CountAsync(ct);
        
        var subscriptions = await query
            .OrderByDescending(s => s.CreationTime)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync(ct);
        
        return (subscriptions, total);
    }

    public async Task<SubscriptionEntity> AddAsync(SubscriptionEntity subscription, CancellationToken ct = default)
    {
        var entry = await _context.Subscriptions.AddAsync(subscription, ct);
        return entry.Entity;
    }

    public Task UpdateAsync(SubscriptionEntity subscription, CancellationToken ct = default)
    {
        _context.Subscriptions.Update(subscription);
        return Task.CompletedTask;
    }

    public async Task DeleteAsync(int id, CancellationToken ct = default)
    {
        var subscription = await _context.Subscriptions.FindAsync(new object[] { id }, ct);
        if (subscription != null)
        {
            subscription.IsDeleted = true;
            subscription.DeletionTime = DateTime.UtcNow;
        }
    }
}