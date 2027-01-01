using DDD.Budgets;
using DDD.Categories;
using DDD.Common;
using DDD.EntityFrameworkCore;
using DDD.Transactions;
using DDD.Wallets;
using DDD.WalletShares;
using Microsoft.EntityFrameworkCore;

namespace DDD.Sync;

public class SyncRepository : ISyncRepository
{
    private readonly AppDbContext _context;

    public SyncRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<IReadOnlyList<Wallet>> GetChangedWalletsAsync(
        Guid customerId, DateTime? since, int limit) =>
        await Changed(
            _context.Wallets.Where(w =>
                w.CustomerId == customerId || SharedWith(customerId).Any(s => s.WalletId == w.Id)),
            since, limit);

    /// <summary>
    /// Kèm cả giao dịch vừa rời khỏi một ví đang xem chung, để máy biết mà xoá theo —
    /// xem <see cref="Transaction.MovedFromWalletId"/>.
    /// </summary>
    public async Task<IReadOnlyList<Transaction>> GetChangedTransactionsAsync(
        Guid customerId, DateTime? since, int limit) =>
        await Changed(
            _context.Transactions
                .IgnoreQueryFilters()
                .Include(t => t.Wallet)
                .Where(t => t.Wallet!.CustomerId == customerId
                    || SharedWith(customerId).Any(s =>
                        s.WalletId == t.WalletId || s.WalletId == t.MovedFromWalletId)),
            since, limit);

    /// <summary>
    /// Danh mục hệ thống (CustomerId null) dùng chung cho mọi người, nên client cần cả
    /// hai loại — thiếu chúng thì giao dịch trong máy trỏ tới danh mục không tồn tại.
    /// </summary>
    public async Task<IReadOnlyList<Category>> GetChangedCategoriesAsync(
        Guid customerId, DateTime? since, int limit) =>
        await Changed(
            _context.Categories
                .Include(c => c.CategoryGroup)
                .Include(c => c.ParentCategory)
                .Where(c => c.CustomerId == customerId || c.CustomerId == null
                    // Danh mục riêng của người chia sẻ ví: giao dịch của họ trỏ tới đây.
                    || SharedWith(customerId).Any(s => s.Wallet!.CustomerId == c.CustomerId)),
            since, limit);

    public async Task<IReadOnlyList<Budget>> GetChangedBudgetsAsync(
        Guid customerId, DateTime? since, int limit) =>
        await Changed(_context.Budgets.Where(b => b.CustomerId == customerId), since, limit);

    private IQueryable<WalletShare> SharedWith(Guid customerId) =>
        _context.WalletShares.Where(s => s.CustomerId == customerId && s.AcceptedAt != null);

    /// <summary>
    /// Lọc theo mốc phiên bản và sắp xếp tăng dần theo mốc đó.
    ///
    /// <c>IgnoreQueryFilters</c> là bắt buộc: query filter mặc định giấu bản ghi đã xoá,
    /// mà đây lại chính là chỗ duy nhất cần thấy chúng.
    /// Sắp xếp tăng dần để khi phải cắt bớt thì phần bị bỏ lại luôn là phần mới hơn,
    /// client chỉ việc hỏi tiếp từ bản ghi cuối cùng nhận được.
    /// </summary>
    private static async Task<IReadOnlyList<T>> Changed<T>(
        IQueryable<T> query, DateTime? since, int limit) where T : class, ISyncable
    {
        query = query.IgnoreQueryFilters();

        if (since.HasValue)
            query = query.Where(e => e.UpdatedAt > since.Value);

        var page = await query
            .OrderBy(e => e.UpdatedAt)
            .Take(limit)
            .ToListAsync();

        if (page.Count < limit || page[^1].UpdatedAt is not { } last) return page;

        // Nhập file hay gộp danh mục ghi cả nghìn bản ghi cùng một mốc. Client hỏi tiếp "sau mốc này" nên cắt
        // ngang nhóm đó là phần còn lại không bao giờ tới máy: gửi trọn nhóm, dù vượt trần.
        return
        [
            .. page.Where(e => e.UpdatedAt < last),
            .. await query.Where(e => e.UpdatedAt == last).ToListAsync(),
        ];
    }
}
