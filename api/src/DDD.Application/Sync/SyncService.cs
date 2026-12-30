using DDD.Budgets;
using DDD.Categories;
using DDD.Common;
using DDD.Transactions;
using DDD.Wallets;

namespace DDD.Sync;

/// <summary>
/// Gói thay đổi cho thiết bị: "từ mốc này tới giờ có gì mới, sửa, hoặc xoá".
/// </summary>
public class SyncService : ISyncService
{
    /// <summary>
    /// Trần số bản ghi mỗi loại cho một lượt gọi.
    ///
    /// Thiết bị mới cài, tài khoản dùng vài năm thì lượt đồng bộ đầu tiên có thể là hàng
    /// chục nghìn giao dịch — trả một cục là hết bộ nhớ máy yếu và timeout đường truyền
    /// kém. Cắt nhỏ rồi để client hỏi tiếp.
    /// </summary>
    private const int PageSize = 500;

    private readonly ISyncRepository _syncRepository;
    private readonly ResourceGuard _guard;

    public SyncService(ISyncRepository syncRepository, ResourceGuard guard)
    {
        _syncRepository = syncRepository;
        _guard = guard;
    }

    public async Task<SyncChangesDto> GetChangesAsync(DateTime? since)
    {
        var customerId = _guard.RequireCustomerId();

        // Chốt mốc trước khi đọc: đọc xong mới lấy giờ thì những bản ghi được ghi trong
        // lúc đang đọc sẽ nằm dưới mốc trả về và không bao giờ được gửi xuống nữa.
        var serverTime = DateTime.UtcNow;

        if (since.HasValue && since.Value.Kind != DateTimeKind.Utc)
            since = since.Value.ToUniversalTime();

        var wallets = await _syncRepository.GetChangedWalletsAsync(customerId, since, PageSize);
        var transactions = await _syncRepository.GetChangedTransactionsAsync(customerId, since, PageSize);
        var categories = await _syncRepository.GetChangedCategoriesAsync(customerId, since, PageSize);
        var budgets = await _syncRepository.GetChangedBudgetsAsync(customerId, since, PageSize);

        var truncated = wallets.Count == PageSize
            || transactions.Count == PageSize
            || categories.Count == PageSize
            || budgets.Count == PageSize;

        var result = new SyncChangesDto
        {
            Since = since,
            HasMore = truncated,
            Wallets = wallets.Select(w => Item(w, MapWallet(w))).ToList(),
            Transactions = transactions.Select(t => Item(t, MapTransaction(t))).ToList(),
            Categories = categories.Select(c => Item(c, MapCategory(c))).ToList(),
            Budgets = budgets.Select(b => Item(b, MapBudget(b))).ToList(),
        };

        // Bị cắt bớt thì tuyệt đối không đẩy con trỏ tới hiện tại — phần chưa gửi nằm
        // sau mốc của bản ghi cuối cùng, đẩy tới đây là mất chúng vĩnh viễn. Lùi con trỏ
        // về bản ghi cuối cùng đã gửi, client hỏi tiếp từ đó.
        result.ServerTime = truncated ? LastCursor(result) : serverTime;

        return result;
    }

    private static DateTime LastCursor(SyncChangesDto changes)
    {
        var stamps = changes.Wallets
            .Concat(changes.Transactions)
            .Concat(changes.Categories)
            .Concat(changes.Budgets)
            .Select(i => i.UpdatedAt)
            .ToList();

        return stamps.Count == 0 ? DateTime.UtcNow : stamps.Min();
    }

    /// <summary>
    /// Bản ghi đã xoá gửi xuống với phần dữ liệu để trống: client chỉ cần biết id và
    /// việc nó đã bị xoá, còn nội dung thì không dùng vào đâu nữa.
    /// </summary>
    private static SyncItemDto<object> Item(ISyncable entity, object data)
    {
        var deleted = entity.DeletedAt.HasValue;

        return new SyncItemDto<object>
        {
            Id = IdOf(entity),
            IsDeleted = deleted,
            UpdatedAt = entity.UpdatedAt ?? entity.CreatedAt,
            Data = deleted ? null : data,
        };
    }

    private static Guid IdOf(ISyncable entity) => entity switch
    {
        Wallet w => w.Id,
        Transaction t => t.Id,
        Category c => c.Id,
        Budget b => b.Id,
        _ => throw new InvalidOperationException($"Chưa hỗ trợ đồng bộ {entity.GetType().Name}."),
    };

    private static WalletSyncDto MapWallet(Wallet w) => new()
    {
        Name = w.Name,
        InitialBalance = w.InitialBalance,
        Currency = w.Currency,
        WalletType = (int)w.WalletType,
        BankName = w.BankName,
        Note = w.Note,
        Color = w.Color,
        IsDefault = w.IsDefault,
        IsActive = w.IsActive,
        ExcludeFromTotal = w.ExcludeFromTotal,
        CreatedAt = w.CreatedAt,
        TargetAmount = w.TargetAmount,
        TargetDate = w.TargetDate,
    };

    private static TransactionSyncDto MapTransaction(Transaction t) => new()
    {
        WalletId = t.WalletId,
        CategoryId = t.CategoryId,
        Description = t.Description,
        Amount = t.Amount,
        TransactionType = (int)t.TransactionType,
        TransactionDate = t.TransactionDate,
        Note = t.Note,
        TransferGroupId = t.TransferGroupId,
        CounterWalletId = t.CounterWalletId,
        IsRecurring = t.RecurringRuleId.HasValue,
        CreatedAt = t.CreatedAt,
    };

    private static CategorySyncDto MapCategory(Category c) => new()
    {
        Name = c.Name,
        CategoryGroupName = c.CategoryGroup?.Name,
        ParentCategoryId = c.ParentCategoryId,
        ParentCategoryName = c.ParentCategory?.Name,
        Icon = c.Icon,
        Color = c.Color,
        TransactionType = (int)c.TransactionType,
        IsActive = c.IsActive,
        IsSystem = c.IsSystem,
        CreatedAt = c.CreatedAt,
    };

    private static BudgetSyncDto MapBudget(Budget b) => new()
    {
        Name = b.Name,
        WalletId = b.WalletId,
        CategoryId = b.CategoryId,
        Amount = b.Amount,
        Currency = b.Currency,
        PeriodType = (int)b.PeriodType,
        StartDate = b.StartDate,
        EndDate = b.EndDate,
        IsRecurring = b.IsRecurring,
        IsActive = b.IsActive,
        CreatedAt = b.CreatedAt,
    };
}
