using DDD.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;

namespace DDD.Notifications;

public class AppNotificationRepository : IAppNotificationRepository
{
    private const int KeepDays = 90;

    private readonly AppDbContext _context;

    public AppNotificationRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<IReadOnlyList<AppNotification>> GetLatestAsync(Guid customerId, int count) =>
        await _context.Notifications
            .AsNoTracking()
            .Where(n => n.CustomerId == customerId)
            .OrderByDescending(n => n.CreatedAt)
            .Take(count)
            .ToListAsync();

    public async Task AddAsync(AppNotification notification)
    {
        _context.Notifications.Add(notification);
        await _context.SaveChangesAsync();

        var oldest = DateTime.UtcNow.AddDays(-KeepDays);
        await _context.Notifications
            .Where(n => n.CustomerId == notification.CustomerId && n.CreatedAt < oldest)
            .ExecuteDeleteAsync();
    }

    public Task MarkReadAsync(Guid customerId, DateTime upTo)
    {
        var now = DateTime.UtcNow;
        return _context.Notifications
            .Where(n => n.CustomerId == customerId && n.ReadAt == null && n.CreatedAt <= upTo)
            .ExecuteUpdateAsync(set => set.SetProperty(n => n.ReadAt, now));
    }
}
