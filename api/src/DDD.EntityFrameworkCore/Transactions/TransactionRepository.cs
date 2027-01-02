using DDD.Common;
using DDD.Budgets;
using DDD.Categories;
using DDD.EntityFrameworkCore;
using DDD.Wallets;
using Microsoft.EntityFrameworkCore;

namespace DDD.Transactions;

public partial class TransactionRepository : ITransactionRepository
{
    private const int MaxPageSize = 100;

    private readonly AppDbContext _context;

    public TransactionRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<Transaction?> GetByIdAsync(Guid id)
    {
        return await _context.Transactions
            .Include(t => t.Wallet)
            .Include(t => t.Category)
            .FirstOrDefaultAsync(t => t.Id == id);
    }

    public async Task<(IEnumerable<Transaction> items, int total)> GetByWalletIdAsync(
        Guid walletId, int page = 1, int pageSize = 50)
    {
        var query = _context.Transactions.Where(t => t.WalletId == walletId);
        return await PageAsync(query, page, pageSize);
    }

    public async Task<(IEnumerable<Transaction> items, int total)> GetByDateRangeAsync(
        Guid walletId, DateTime startDate, DateTime endDate, int page = 1, int pageSize = 50)
    {
        var query = _context.Transactions
            .Where(t => t.WalletId == walletId
                && t.TransactionDate >= startDate
                && t.TransactionDate <= endDate);

        return await PageAsync(query, page, pageSize);
    }

    public async Task<(IEnumerable<Transaction> items, int total)> GetAllAsync(
        int page = 1, int pageSize = 10, string? search = null)
    {
        var query = _context.Transactions.AsQueryable();

        if (!string.IsNullOrWhiteSpace(search))
        {
            var s = search.Trim();
            query = query.Where(t => EF.Functions.ILike(t.Description, $"%{s}%"));
        }

        return await PageAsync(query, page, pageSize);
    }

    public async Task<(IEnumerable<Transaction> items, int total)> GetByCustomerAsync(
        Guid customerId,
        Guid? walletId,
        DateTime? startDate,
        DateTime? endDate,
        int page = 1,
        int pageSize = 50)
    {
        var query = _context.Transactions.Where(t => t.Wallet!.CustomerId == customerId);

        if (walletId.HasValue)
            query = query.Where(t => t.WalletId == walletId.Value);

        if (startDate.HasValue)
            query = query.Where(t => t.TransactionDate >= startDate.Value);

        if (endDate.HasValue)
            query = query.Where(t => t.TransactionDate <= endDate.Value);

        return await PageAsync(query, page, pageSize);
    }

    private static async Task<(IEnumerable<Transaction> items, int total)> PageAsync(
        IQueryable<Transaction> query, int page, int pageSize)
    {
        page = Math.Max(1, page);
        pageSize = pageSize <= 0 ? 50 : Math.Min(pageSize, MaxPageSize);

        var total = await query.CountAsync();
        var items = await query
            .Include(t => t.Wallet)
            .Include(t => t.Category)
            .OrderByDescending(t => t.TransactionDate)
            .ThenByDescending(t => t.CreatedAt)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync();

        return (items, total);
    }

    public async Task<decimal> GetNetAmountByWalletIdAsync(Guid walletId, DayZone zone)
    {
        var tomorrow = zone.StartOfTomorrowUtc(DateTime.UtcNow);

        // Cộng bằng SQL. Dấu suy từ TransactionType để khớp với TransactionTypeExtensions.BalanceSign.
        return await _context.Transactions
            .Where(t => t.WalletId == walletId && t.TransactionDate < tomorrow)
            .SumAsync(t => (decimal?)(
                t.TransactionType == TransactionType.Expense || t.TransactionType == TransactionType.TransferOut
                    || t.TransactionType == TransactionType.DebtOut
                    || t.TransactionType == TransactionType.AdjustmentDecrease
                    ? -t.Amount
                    : t.Amount)) ?? 0m;
    }

    public async Task<IReadOnlySet<Guid>> GetWalletIdsWithOtherRecordersAsync(Guid ownerId) =>
        (await _context.Transactions
            .Where(t => t.Wallet!.CustomerId == ownerId
                && t.CreatedByCustomerId != null && t.CreatedByCustomerId != ownerId)
            .Select(t => t.WalletId)
            .Distinct()
            .ToListAsync()).ToHashSet();

    public async Task<IReadOnlyDictionary<Guid, decimal>> GetNetAmountByWalletIdsAsync(IEnumerable<Guid> walletIds, DayZone zone)
    {
        var ids = walletIds.Distinct().ToList();
        if (ids.Count == 0) return new Dictionary<Guid, decimal>();

        var tomorrow = zone.StartOfTomorrowUtc(DateTime.UtcNow);

        var rows = await _context.Transactions
            .Where(t => ids.Contains(t.WalletId) && t.TransactionDate < tomorrow)
            .GroupBy(t => t.WalletId)
            .Select(g => new
            {
                WalletId = g.Key,
                Net = g.Sum(t =>
                    t.TransactionType == TransactionType.Expense || t.TransactionType == TransactionType.TransferOut
                        || t.TransactionType == TransactionType.DebtOut
                        || t.TransactionType == TransactionType.AdjustmentDecrease
                        ? -t.Amount
                        : t.Amount)
            })
            .ToListAsync();

        return rows.ToDictionary(r => r.WalletId, r => r.Net);
    }

    public async Task<decimal> GetSpentAmountAsync(Budget budget, DayZone zone)
    {
        var query = SpentQuery(budget, zone);

        if (budget.IsRemaining)
        {
            var covered = await BudgetedCategoryIdsAsync(budget);
            query = query.Where(t => t.CategoryId == null
                || (!covered.Contains(t.CategoryId.Value)
                    && (t.Category!.ParentCategoryId == null
                        || !covered.Contains(t.Category.ParentCategoryId.Value))));
        }
        else if (budget.CategoryId.HasValue)
        {
            // Ngân sách của danh mục cha bao trùm cả các danh mục con (tối đa hai cấp).
            var ids = budget.CategoryIds.ToList();
            query = query.Where(t => ids.Contains(t.CategoryId!.Value)
                || ids.Contains(t.Category!.ParentCategoryId!.Value));
        }

        return await query.SumAsync(t => (decimal?)t.Amount) ?? 0m;
    }

    /// <summary>
    /// Danh mục đã có ngân sách riêng cùng phạm vi, cùng kỳ. So đúng hai mốc ngày: ngân sách
    /// tuần của "Cà phê" không làm "Cà phê" biến khỏi phần còn lại của cả tháng.
    /// </summary>
    private async Task<List<Guid>> BudgetedCategoryIdsAsync(Budget budget)
    {
        var siblings = await _context.Budgets
            .AsNoTracking()
            .Where(b => b.CustomerId == budget.CustomerId
                && b.WalletId == budget.WalletId
                && b.Currency == budget.Currency
                && b.StartDate == budget.StartDate
                && b.EndDate == budget.EndDate
                && b.CategoryId != null)
            .ToListAsync();

        return siblings.SelectMany(b => b.CategoryIds).Distinct().ToList();
    }

    public async Task<IReadOnlyDictionary<Guid, decimal>> GetSpentAmountsAsync(IEnumerable<Budget> budgets, DayZone zone)
    {
        // Mỗi ngân sách có bộ lọc riêng (kỳ/ví/danh mục khác nhau) nên không gộp được
        // thành một GROUP BY. Số ngân sách của một người rất nhỏ và mỗi truy vấn là một
        // SUM đi thẳng qua index, nên vòng lặp này chấp nhận được.
        var result = new Dictionary<Guid, decimal>();

        foreach (var budget in budgets)
            result[budget.Id] = await GetSpentAmountAsync(budget, zone);

        return result;
    }

    private IQueryable<Transaction> SpentQuery(Budget budget, DayZone zone)
    {
        // Chỉ tính khoản chi thật: chuyển tiền giữa hai ví của cùng người dùng không phải chi tiêu.
        // Lọc theo loại tiền của ví — hạn mức tính bằng VND không được cộng khoản chi bằng USD.
        // Khoản ghi cho ngày tương lai chưa tiêu nên chưa trừ vào hạn mức.
        // Hai mốc của ngân sách là ngày lịch (lưu thành 00:00 UTC), phải đổi ra giờ của người dùng: so thẳng
        // thì khoản chi lúc 6 giờ sáng mùng 1 ở Việt Nam rơi vào tháng trước. EndDate tính cả ngày đó.
        var now = DateTime.UtcNow;
        var start = zone.StartUtc(DateOnly.FromDateTime(budget.StartDate));
        var exclusiveEnd = zone.StartUtc(DateOnly.FromDateTime(budget.EndDate).AddDays(1));

        var query = _context.Transactions
            .Where(t => t.TransactionType == TransactionType.Expense
                && !t.ExcludeFromReport
                && t.Wallet!.CustomerId == budget.CustomerId
                && t.Wallet.Currency == budget.Currency
                && t.TransactionDate >= start
                && t.TransactionDate < exclusiveEnd
                && t.TransactionDate <= now);

        return budget.WalletId is { } walletId ? query.Where(t => t.WalletId == walletId) : query;
    }

    public async Task<IReadOnlyList<Guid>> GetOwnersWithChangesSinceAsync(DateTime since)
    {
        var now = DateTime.UtcNow;

        // Bỏ query filter: xoá một khoản chi cũng làm số đã tiêu đổi.
        return await _context.Transactions
            .IgnoreQueryFilters()
            .Where(t => t.UpdatedAt > since || (t.TransactionDate > since && t.TransactionDate <= now))
            .Select(t => t.Wallet!.CustomerId)
            .Distinct()
            .ToListAsync();
    }

    public async Task<Transaction?> GetByRecurringRuleOccurrenceAsync(Guid recurringRuleId, DateTime occurrence)
    {
        // Bỏ query filter: một kỳ đã sinh rồi bị người dùng xoá thì cũng không được sinh lại.
        return await _context.Transactions
            .IgnoreQueryFilters()
            .FirstOrDefaultAsync(t => t.RecurringRuleId == recurringRuleId && t.TransactionDate == occurrence);
    }

    /// <summary>
    /// "Tiền vào" là tiền thật sự chảy vào ví, không chỉ mỗi thu nhập.
    ///
    /// Khoản vay (<see cref="TransactionType.Debt"/>) cũng làm số dư tăng — nó có
    /// <c>BalanceSign</c> dương — nên bỏ nó ra ngoài thì phần tóm tắt mâu thuẫn với
    /// chính số dư ngay bên trên: ví tăng tiền mà "Tiền vào" vẫn là 0.
    /// </summary>
    private static decimal SumIncoming(IEnumerable<(TransactionType Type, decimal Total)> rows) =>
        rows.Where(r => r.Type is TransactionType.Income or TransactionType.Debt)
            .Sum(r => r.Total);

    /// <summary>
    /// Đối xứng với <see cref="SumIncoming"/>: trả nợ/cho vay
    /// (<see cref="TransactionType.DebtOut"/>) cũng làm số dư giảm như chi tiêu thật, nên
    /// phải gộp vào đây chứ không chỉ mỗi <see cref="TransactionType.Expense"/>.
    /// </summary>
    private static decimal SumOutgoing(IEnumerable<(TransactionType Type, decimal Total)> rows) =>
        rows.Where(r => r.Type is TransactionType.Expense or TransactionType.DebtOut)
            .Sum(r => r.Total);

    public async Task<(decimal income, decimal expense)> GetMonthlyTotalsAsync(
        Guid customerId, FinancialMonth month, DayZone zone, string currency, Guid? walletId = null)
    {
        // Một lần quét, gộp cả thu lẫn chi.
        var rows = await MonthQuery(customerId, month, zone, currency, walletId)
            .GroupBy(t => t.TransactionType)
            .Select(g => new { Type = g.Key, Total = g.Sum(t => t.Amount) })
            .ToListAsync();

        var totals = rows.Select(r => (r.Type, r.Total)).ToList();
        return (SumIncoming(totals), SumOutgoing(totals));
    }

    public async Task<TransactionTotalsRow> GetTotalsAsync(
        Guid customerId, Guid? walletId, DateTime? startDate, DateTime? endDate, string currency)
    {
        var query = _context.Transactions
            .Where(t => t.Wallet!.CustomerId == customerId && t.Wallet.Currency == currency);

        if (walletId.HasValue)
            query = query.Where(t => t.WalletId == walletId.Value);

        if (startDate.HasValue)
            query = query.Where(t => t.TransactionDate >= startDate.Value);

        if (endDate.HasValue)
            query = query.Where(t => t.TransactionDate <= endDate.Value);

        var count = await query.CountAsync();

        // Gom theo loại rồi mới tách: hai vế chuyển tiền không cộng vào thu/chi nhưng
        // vẫn phải trả về, để phần tóm tắt của sổ giao dịch giải thích được vì sao danh
        // sách có một dòng cộng tiền mà "tiền vào" lại bằng 0.
        var grouped = await query
            .GroupBy(t => new { t.TransactionType, t.ExcludeFromReport })
            .Select(g => new
            {
                Type = g.Key.TransactionType,
                Excluded = g.Key.ExcludeFromReport,
                Total = g.Sum(t => t.Amount)
            })
            .ToListAsync();

        var cashFlow = grouped.Where(r => !r.Excluded).Select(r => (r.Type, r.Total)).ToList();
        var excluded = grouped.Where(r => r.Excluded).Select(r => (r.Type, r.Total)).ToList();

        decimal SumOf(TransactionType type)
            => grouped.Where(r => r.Type == type).Sum(r => r.Total);

        return new TransactionTotalsRow(
            Income: SumIncoming(cashFlow),
            Expense: SumOutgoing(cashFlow),
            TransferIn: SumOf(TransactionType.TransferIn),
            TransferOut: SumOf(TransactionType.TransferOut),
            AdjustmentIncrease: SumOf(TransactionType.AdjustmentIncrease),
            AdjustmentDecrease: SumOf(TransactionType.AdjustmentDecrease),
            ExcludedIncome: SumIncoming(excluded),
            ExcludedExpense: SumOutgoing(excluded),
            Count: count);
    }

    public async Task<IReadOnlyList<CategorySpendingRow>> GetTopSpendingAsync(
        Guid customerId, FinancialMonth month, DayZone zone, string currency, int take, Guid? walletId = null)
    {
        // Gom theo CategoryId trước rồi mới join sang Categories: gộp thẳng cột của bảng
        // liên kết vào khoá GroupBy thì EF không dịch được sang SQL.
        // Danh mục con gộp vào danh mục cha, để khớp với "đã chi" của ngân sách danh mục cha.
        var totals = await MonthQuery(customerId, month, zone, currency, walletId)
            .Where(t => (t.TransactionType == TransactionType.Expense
                    || t.TransactionType == TransactionType.DebtOut)
                && t.CategoryId != null)
            .Select(t => new { CategoryId = t.Category!.ParentCategoryId ?? t.CategoryId!.Value, t.Amount })
            .GroupBy(x => x.CategoryId)
            .Select(g => new { CategoryId = g.Key, Amount = g.Sum(x => x.Amount) })
            .OrderByDescending(x => x.Amount)
            .Take(take)
            .Join(_context.Categories,
                x => x.CategoryId,
                c => c.Id,
                (x, c) => new CategorySpendingRow(c.Id, c.Name, c.Icon, c.Color, x.Amount))
            .ToListAsync();

        return totals.OrderByDescending(r => r.Amount).ToList();
    }

    public async Task<IEnumerable<Transaction>> GetRecentByCustomerAsync(
        Guid customerId, int take, Guid? walletId = null)
    {
        // Khoản ghi trước cho tháng sau có ngày lớn nhất, không chặn thì nó chiếm hết chỗ
        // của những giao dịch vừa xảy ra thật.
        var now = DateTime.UtcNow;

        return await _context.Transactions
            .Where(t => t.Wallet!.CustomerId == customerId
                && t.TransactionDate <= now
                && (walletId == null || t.WalletId == walletId))
            .Include(t => t.Wallet)
            .Include(t => t.Category)
            .OrderByDescending(t => t.TransactionDate)
            .ThenByDescending(t => t.CreatedAt)
            .Take(take)
            .ToListAsync();
    }

    /// <summary>
    /// Giao dịch thu/chi của một người dùng trong tháng, giới hạn theo loại tiền. Vay/nợ
    /// có tính, như <see cref="SumIncoming"/>: bỏ ra thì tổng quan lệch với báo cáo.
    ///
    /// Bỏ giao dịch có ngày nằm ở tương lai: báo cáo nói "đã thu / đã chi" nên khoản đặt
    /// trước cho tuần sau chưa được tính vào, dù nó vẫn nằm trong tháng này.
    /// </summary>
    private IQueryable<Transaction> MonthQuery(
        Guid customerId, FinancialMonth month, DayZone zone, string currency, Guid? walletId = null) =>
        CashFlowQuery(customerId, zone.StartUtc(month.First), zone.StartUtc(month.Next), currency, walletId);

    private IQueryable<Transaction> CashFlowQuery(
        Guid customerId, DateTime from, DateTime before, string currency, Guid? walletId)
    {
        var now = DateTime.UtcNow;

        return _context.Transactions
            .Where(t => t.Wallet!.CustomerId == customerId
                && t.Wallet.Currency == currency
                && (walletId == null || t.WalletId == walletId)
                && t.TransactionDate >= from
                && t.TransactionDate < before
                && t.TransactionDate <= now
                && !t.ExcludeFromReport
                && (t.TransactionType == TransactionType.Income
                    || t.TransactionType == TransactionType.Debt
                    || t.TransactionType == TransactionType.Expense
                    || t.TransactionType == TransactionType.DebtOut));
    }

    public async Task<Transaction> AddAsync(Transaction transaction)
    {
        _context.Transactions.Add(transaction);
        await _context.SaveChangesAsync();
        return transaction;
    }

    public async Task AddTransferAsync(Transaction outgoing, Transaction incoming)
    {
        _context.Transactions.AddRange(outgoing, incoming);
        await _context.SaveChangesAsync();
    }

    public async Task UpdateAsync(Transaction transaction)
    {
        _context.Transactions.Update(transaction);

        // Ảnh chỉ đổi qua AddPhotoAsync/RemovePhotoAsync; ghi lại mảng đã đọc lúc đầu là đè mất ảnh vừa gửi lên.
        _context.Entry(transaction).Property(t => t.PhotoIds).IsModified = false;
        await _context.SaveChangesAsync();
    }

    public async Task UpdateManyAsync(IReadOnlyCollection<Transaction> transactions)
    {
        _context.Transactions.UpdateRange(transactions);
        foreach (var transaction in transactions)
            _context.Entry(transaction).Property(t => t.PhotoIds).IsModified = false;

        await _context.SaveChangesAsync();
    }

    // Sửa thẳng trên mảng ở DB chứ không đọc ra ghi lại: hai ảnh gửi lên cùng lúc thì ảnh sau đè mất ảnh trước.
    public Task AddPhotoAsync(Guid id, Guid photoId) =>
        _context.Database.ExecuteSqlAsync($"""
            UPDATE "Transactions"
            SET "PhotoIds" = array_append("PhotoIds", {photoId}), "UpdatedAt" = {DateTime.UtcNow}
            WHERE "Id" = {id} AND NOT "PhotoIds" @> ARRAY[{photoId}]
            """);

    public Task RemovePhotoAsync(Guid id, Guid photoId) =>
        _context.Database.ExecuteSqlAsync($"""
            UPDATE "Transactions"
            SET "PhotoIds" = array_remove("PhotoIds", {photoId}), "UpdatedAt" = {DateTime.UtcNow}
            WHERE "Id" = {id}
            """);

    public async Task<IReadOnlyDictionary<Guid, List<Guid>>> GetPhotoIdsAsync(IEnumerable<Guid> transactionIds)
    {
        var ids = transactionIds.ToList();
        return await _context.Transactions
            .AsNoTracking()
            .Where(t => ids.Contains(t.Id))
            .ToDictionaryAsync(t => t.Id, t => t.PhotoIds);
    }

    public async Task DeleteAsync(Guid id)
    {
        var transaction = await _context.Transactions.FirstOrDefaultAsync(t => t.Id == id);
        if (transaction == null) return;

        var now = DateTime.UtcNow;

        if (transaction.TransferGroupId.HasValue)
        {
            // Xoá cả cặp: giữ lại một vế sẽ làm sai số dư của ví bên kia.
            var pair = await _context.Transactions
                .Where(t => t.TransferGroupId == transaction.TransferGroupId)
                .ToListAsync();

            foreach (var leg in pair)
                leg.DeletedAt = now;
        }
        else
        {
            // Xoá mềm: lịch sử tài chính không xoá cứng vì lỡ tay là mất vĩnh viễn.
            transaction.DeletedAt = now;
        }

        await _context.SaveChangesAsync();
    }
}
