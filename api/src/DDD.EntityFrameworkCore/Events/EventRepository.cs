using DDD.EntityFrameworkCore;
using DDD.Transactions;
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

    public async Task<IReadOnlyList<Event>> GetSharedWithAsync(Guid customerId) =>
        await _context.Events
            .Include(e => e.Customer)
            .Where(e => e.CustomerId != customerId
                && _context.WalletShares.Any(s =>
                    s.WalletId == e.WalletId && s.CustomerId == customerId && s.AcceptedAt != null))
            .ToListAsync();

    public async Task<IReadOnlyList<EventFlowRow>> GetFlowsAsync(Guid customerId)
    {
        var now = DateTime.UtcNow;

        return await _context.Transactions
            .Where(t => t.EventId != null
                && (t.Wallet!.CustomerId == customerId
                    || (t.WalletId == t.Event!.WalletId
                        && _context.WalletShares.Any(s =>
                            s.WalletId == t.WalletId && s.CustomerId == customerId && s.AcceptedAt != null)))
                && t.TransactionDate <= now
                && (t.TransactionType == TransactionType.Income
                    || t.TransactionType == TransactionType.Debt
                    || t.TransactionType == TransactionType.Expense
                    || t.TransactionType == TransactionType.DebtOut))
            .Select(t => new { EventId = t.EventId!.Value, t.Wallet!.Currency, t.TransactionType, t.Amount })
            .GroupBy(x => new { x.EventId, x.Currency, x.TransactionType })
            .Select(g => new EventFlowRow(
                g.Key.EventId, g.Key.Currency, g.Key.TransactionType, g.Sum(x => x.Amount)))
            .ToListAsync();
    }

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
