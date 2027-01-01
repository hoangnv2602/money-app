using DDD.Common;
using Microsoft.EntityFrameworkCore;

namespace DDD.Transactions;

public partial class TransactionRepository
{
    public async Task<IReadOnlyList<ReportRow>> GetReportRowsAsync(
        Guid customerId, string currency, DateTime from, DateTime before, Guid? walletId, Guid? categoryId) =>
        await InCategory(CashFlowQuery(customerId, from, before, currency, walletId), categoryId)
            .Select(t => new
            {
                t.CategoryId,
                t.TransactionType,
                CreatorId = t.CreatedByCustomerId ?? t.Wallet!.CustomerId,
                t.Amount
            })
            .GroupBy(x => new { x.CategoryId, x.TransactionType, x.CreatorId })
            .Select(g => new ReportRow(
                g.Key.CategoryId, g.Key.TransactionType, g.Key.CreatorId, g.Sum(x => x.Amount)))
            .ToListAsync();

    public async Task<IReadOnlyList<DailyCashFlowRow>> GetCashFlowAsync(
        Guid customerId, string currency, DateTime from, DateTime before, DayZone zone,
        Guid? walletId, Guid? categoryId)
    {
        // Cắt ngày ở đây chứ không ở SQL, cùng lý do với GetDailyFlowAsync.
        var rows = await InCategory(CashFlowQuery(customerId, from, before, currency, walletId), categoryId)
            .Select(t => new { t.TransactionDate, t.TransactionType, t.Amount })
            .ToListAsync();

        return rows
            .GroupBy(r => (Day: zone.Today(r.TransactionDate), r.TransactionType))
            .Select(g => new DailyCashFlowRow(g.Key.Day, g.Key.TransactionType, g.Sum(r => r.Amount)))
            .ToList();
    }

    public async Task<decimal> GetNetBeforeAsync(IReadOnlyCollection<Guid> walletIds, DateTime before)
    {
        var rows = await _context.Transactions
            .Where(t => walletIds.Contains(t.WalletId) && t.TransactionDate < before)
            .GroupBy(t => t.TransactionType)
            .Select(g => new { Type = g.Key, Amount = g.Sum(t => t.Amount) })
            .ToListAsync();

        return rows.Sum(r => r.Type.BalanceSign() * r.Amount);
    }

    private static IQueryable<Transaction> InCategory(IQueryable<Transaction> query, Guid? categoryId) =>
        categoryId == null
            ? query
            : query.Where(t => t.CategoryId == categoryId || t.Category!.ParentCategoryId == categoryId);
}
