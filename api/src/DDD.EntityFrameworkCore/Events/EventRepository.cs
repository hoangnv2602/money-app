using DDD.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;

namespace DDD.Events;

public class EventRepository : IEventRepository
{
    private readonly AppDbContext _context;

    public EventRepository(AppDbContext context)
    {
        _context = context;
    }

    public Task<Event?> GetByIdAsync(Guid id) => _context.Events.FirstOrDefaultAsync(e => e.Id == id);

    public async Task<IReadOnlyList<Event>> GetByCustomerIdAsync(Guid customerId) =>
        await _context.Events
            .Where(e => e.CustomerId == customerId)
            .OrderByDescending(e => e.StartDate)
            .ThenByDescending(e => e.CreatedAt)
            .ToListAsync();

    public async Task AddAsync(Event entity)
    {
        _context.Events.Add(entity);
        await _context.SaveChangesAsync();
    }

    public async Task UpdateAsync(Event entity)
    {
        _context.Events.Update(entity);
        await _context.SaveChangesAsync();
    }

    public Task DeleteAsync(Guid id)
    {
        var strategy = _context.Database.CreateExecutionStrategy();

        return strategy.ExecuteAsync(async () =>
        {
            await using var transaction = await _context.Database.BeginTransactionAsync();

            // Khoá ngoại SetNull cũng gỡ được, nhưng nó không đóng dấu UpdatedAt nên máy của
            // người dùng không bao giờ biết giao dịch đã rời sự kiện.
            var now = DateTime.UtcNow;
            await _context.Transactions
                .Where(t => t.EventId == id)
                .ExecuteUpdateAsync(set => set
                    .SetProperty(t => t.EventId, (Guid?)null)
                    .SetProperty(t => t.UpdatedAt, now));
            await _context.Events.Where(e => e.Id == id).ExecuteDeleteAsync();

            await transaction.CommitAsync();
        });
    }
}
