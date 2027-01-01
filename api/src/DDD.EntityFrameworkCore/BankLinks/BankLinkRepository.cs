using DDD.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;
using Npgsql;

namespace DDD.BankLinks;

public class BankLinkRepository : IBankLinkRepository
{
    private readonly AppDbContext _context;

    public BankLinkRepository(AppDbContext context)
    {
        _context = context;
    }

    public Task<BankLink?> GetByWalletIdAsync(Guid walletId) =>
        _context.BankLinks.Include(l => l.Wallet).FirstOrDefaultAsync(l => l.WalletId == walletId);

    public Task<BankLink?> GetByKeyHashAsync(string keyHash) =>
        _context.BankLinks.FirstOrDefaultAsync(l => l.KeyHash == keyHash);

    public async Task<IReadOnlyList<BankLink>> GetByCustomerIdAsync(Guid customerId) =>
        await _context.BankLinks.Include(l => l.Wallet)
            .Where(l => l.Wallet!.CustomerId == customerId)
            .OrderBy(l => l.CreatedAt)
            .ToListAsync();

    public async Task AddAsync(BankLink link)
    {
        _context.BankLinks.Add(link);
        await _context.SaveChangesAsync();
    }

    public async Task UpdateAsync(BankLink link)
    {
        _context.BankLinks.Update(link);
        await _context.SaveChangesAsync();
    }

    public async Task DeleteAsync(BankLink link)
    {
        _context.BankLinks.Remove(link);
        await _context.SaveChangesAsync();
    }

    public async Task<bool> AddTransactionAsync(BankLink link, BankTransaction transaction)
    {
        link.LastReceivedAt = DateTime.UtcNow;
        _context.BankTransactions.Add(transaction);
        try
        {
            await _context.SaveChangesAsync();
            return true;
        }
        catch (DbUpdateException ex) when (ex.InnerException is PostgresException { SqlState: PostgresErrorCodes.UniqueViolation })
        {
            return false;
        }
    }

    public async Task<IReadOnlyList<BankTransaction>> GetPendingAsync(Guid customerId, int limit) =>
        await _context.BankTransactions.Include(t => t.BankLink!.Wallet)
            .Where(t => t.HandledAt == null && t.BankLink!.Wallet!.CustomerId == customerId)
            .OrderByDescending(t => t.OccurredAt)
            .Take(limit)
            .ToListAsync();

    public Task<BankTransaction?> GetTransactionAsync(Guid id) =>
        _context.BankTransactions.Include(t => t.BankLink).FirstOrDefaultAsync(t => t.Id == id);

    public Task MarkHandledAsync(Guid id) =>
        _context.BankTransactions.Where(t => t.Id == id && t.HandledAt == null)
            .ExecuteUpdateAsync(set => set.SetProperty(t => t.HandledAt, DateTime.UtcNow));
}
