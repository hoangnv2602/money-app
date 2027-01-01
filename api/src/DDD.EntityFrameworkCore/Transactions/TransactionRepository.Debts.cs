using Microsoft.EntityFrameworkCore;

namespace DDD.Transactions;

public partial class TransactionRepository
{
    public async Task<IReadOnlyList<DebtRow>> GetDebtRowsAsync(Guid customerId, DateTime now) =>
        await DebtQuery(customerId)
            .Where(t => t.TransactionDate <= now)
            .Select(t => new DebtRow(
                t.Counterparty, t.Wallet!.Currency, t.TransactionType, t.Amount, t.TransactionDate, t.DueDate, t.WalletId))
            .ToListAsync();

    public async Task<IReadOnlyList<Transaction>> GetDebtTransactionsAsync(Guid customerId) =>
        await DebtQuery(customerId)
            .Include(t => t.Wallet)
            .Include(t => t.Category)
            .OrderByDescending(t => t.TransactionDate)
            .ThenByDescending(t => t.CreatedAt)
            .ToListAsync();

    private IQueryable<Transaction> DebtQuery(Guid customerId) =>
        _context.Transactions.Where(t => t.Wallet!.CustomerId == customerId
            && (t.TransactionType == TransactionType.Debt || t.TransactionType == TransactionType.DebtOut));
}
