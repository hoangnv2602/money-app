using Microsoft.EntityFrameworkCore;

namespace DDD.Transactions;

public partial class TransactionRepository
{
    public async Task<IReadOnlyList<Transaction>> GetAllAsync(
        Guid customerId, Guid? walletId, DateTime? startDate, DateTime? endDate) =>
        await _context.Transactions
            .AsNoTracking()
            .Include(t => t.Category)
            .Include(t => t.Wallet)
            .Where(t => t.Wallet!.CustomerId == customerId
                && (walletId == null || t.WalletId == walletId)
                && (startDate == null || t.TransactionDate >= startDate)
                && (endDate == null || t.TransactionDate <= endDate))
            .OrderByDescending(t => t.TransactionDate)
            .ThenByDescending(t => t.CreatedAt)
            .ToListAsync();

    public async Task AddRangeAsync(IReadOnlyCollection<Transaction> transactions)
    {
        _context.Transactions.AddRange(transactions);
        await _context.SaveChangesAsync();
    }

    public async Task<IReadOnlySet<Guid>> GetExistingIdsAsync(IReadOnlyCollection<Guid> ids) =>
        await _context.Transactions
            .IgnoreQueryFilters()
            .Where(t => ids.Contains(t.Id))
            .Select(t => t.Id)
            .ToHashSetAsync();

    public async Task<int> DeleteRangeAsync(Guid customerId, IReadOnlyCollection<Guid> ids)
    {
        // Xoá một vế chuyển tiền là lệch số dư ví kia, mà file nhập không bao giờ sinh ra khoản đó.
        var transactions = await _context.Transactions
            .Where(t => ids.Contains(t.Id)
                && t.Wallet!.CustomerId == customerId
                && t.TransferGroupId == null)
            .ToListAsync();

        var now = DateTime.UtcNow;
        foreach (var transaction in transactions) transaction.DeletedAt = now;
        await _context.SaveChangesAsync();
        return transactions.Count;
    }
}
