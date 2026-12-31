using DDD.Common;
using Microsoft.EntityFrameworkCore;

namespace DDD.Transactions;

public partial class TransactionRepository
{
    public async Task<(IEnumerable<Transaction> items, int total)> SearchAsync(
        TransactionSearchFilter filter, int page, int pageSize) =>
        await PageAsync(await SearchQueryAsync(filter), page, pageSize);

    public async Task<IReadOnlyList<CashFlowRow>> GetSearchTotalsAsync(TransactionSearchFilter filter) =>
        await (await SearchQueryAsync(filter))
            .Select(t => new { t.Wallet!.Currency, t.TransactionType, t.ExcludeFromReport, t.Amount })
            .GroupBy(x => new { x.Currency, x.TransactionType, x.ExcludeFromReport })
            .Select(g => new CashFlowRow(
                g.Key.Currency, g.Key.TransactionType, g.Key.ExcludeFromReport, g.Sum(x => x.Amount), g.Count()))
            .ToListAsync();

    public async Task<IReadOnlyList<DailyFlowRow>> GetDailyFlowAsync(
        Guid customerId, Guid? walletId, DateTime from, DateTime before)
    {
        // Cộng 7 giờ rồi mới cắt ngày: giao dịch lúc 6 giờ sáng ở Việt Nam vẫn là hôm trước theo UTC.
        var rows = await _context.Transactions
            .Where(t => t.Wallet!.CustomerId == customerId
                && (walletId == null || t.WalletId == walletId)
                && t.TransactionDate >= from
                && t.TransactionDate < before)
            .Select(t => new { Day = t.TransactionDate.AddHours(7).Date, t.Wallet!.Currency, t.TransactionType, t.Amount })
            .GroupBy(x => new { x.Day, x.Currency, x.TransactionType })
            .Select(g => new
            {
                g.Key.Day,
                g.Key.Currency,
                g.Key.TransactionType,
                Amount = g.Sum(x => x.Amount),
                Count = g.Count()
            })
            .ToListAsync();

        return rows
            .Select(r => new DailyFlowRow(
                DateOnly.FromDateTime(r.Day), r.Currency, r.TransactionType, r.Amount, r.Count))
            .ToList();
    }

    public async Task<decimal> GetNetBeforeAsync(
        Guid customerId, Guid? walletId, string currency, DateTime before)
    {
        var rows = await _context.Transactions
            .Where(t => t.Wallet!.CustomerId == customerId
                && t.Wallet.Currency == currency
                && (walletId == null || t.WalletId == walletId)
                && t.TransactionDate < before)
            .GroupBy(t => t.TransactionType)
            .Select(g => new { Type = g.Key, Amount = g.Sum(t => t.Amount) })
            .ToListAsync();

        return rows.Sum(r => r.Type.BalanceSign() * r.Amount);
    }

    private async Task<IQueryable<Transaction>> SearchQueryAsync(TransactionSearchFilter filter)
    {
        var query = _context.Transactions.Where(t => t.Wallet!.CustomerId == filter.CustomerId);

        if (filter.WalletId is { } walletId) query = query.Where(t => t.WalletId == walletId);
        if (filter.EventId is { } eventId) query = query.Where(t => t.EventId == eventId);
        if (filter.CategoryId is { } categoryId)
            query = query.Where(t => t.CategoryId == categoryId || t.Category!.ParentCategoryId == categoryId);
        if (filter.Types is { } types) query = query.Where(t => types.Contains(t.TransactionType));
        if (filter.MinAmount is { } min) query = query.Where(t => t.Amount >= min);
        if (filter.MaxAmount is { } max) query = query.Where(t => t.Amount <= max);
        if (filter.StartDate is { } start) query = query.Where(t => t.TransactionDate >= start);
        if (filter.EndDate is { } end) query = query.Where(t => t.TransactionDate <= end);
        if (string.IsNullOrWhiteSpace(filter.Keyword)) return query;

        // So chữ ở đây chứ không bằng SQL: bỏ dấu tiếng Việt trong Postgres cần cài thêm phần mở rộng
        // unaccent, còn sổ của một người chỉ vài nghìn dòng.
        var texts = await query
            .Select(t => new
            {
                t.Id, t.Description, t.Note, t.Counterparty, Category = t.Category!.Name, Wallet = t.Wallet!.Name
            })
            .ToListAsync();
        var ids = texts
            .Where(t => VietnameseText.Contains(
                [t.Description, t.Note, t.Counterparty, t.Category, t.Wallet], filter.Keyword))
            .Select(t => t.Id)
            .ToList();

        return _context.Transactions.Where(t => ids.Contains(t.Id));
    }
}
