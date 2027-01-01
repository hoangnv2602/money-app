using DDD.Budgets;
using DDD.Categories;
using DDD.Common;
using DDD.Customers;
using DDD.Transactions;
using DDD.Wallets;
using DDD.WalletShares;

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
    private readonly IWalletShareRepository _shareRepository;
    private readonly ICustomerRepository _customerRepository;
    private readonly ResourceGuard _guard;

    public SyncService(
        ISyncRepository syncRepository,
        IWalletShareRepository shareRepository,
        ICustomerRepository customerRepository,
        ResourceGuard guard)
    {
        _syncRepository = syncRepository;
        _shareRepository = shareRepository;
        _customerRepository = customerRepository;
        _guard = guard;
    }

    public async Task<SyncChangesDto> GetChangesAsync(DateTime? since)
    {
        var customerId = _guard.RequireCustomerId();

        // App gọi vào đây mỗi phút, nên người dùng đi nước khác là việc chạy nền theo kịp ngay.
        if (_guard.ReportedTimeZone is { Length: > 0 } timeZone)
            await _customerRepository.SetTimeZoneAsync(customerId, timeZone);
        if (_guard.ReportedLanguage is { Length: > 0 } language)
            await _customerRepository.SetLanguageAsync(customerId, language);

        // Chốt mốc trước khi đọc: đọc xong mới lấy giờ thì những bản ghi được ghi trong
        // lúc đang đọc sẽ nằm dưới mốc trả về và không bao giờ được gửi xuống nữa.
        var serverTime = DateTime.UtcNow;

        if (since.HasValue && since.Value.Kind != DateTimeKind.Utc)
            since = since.Value.ToUniversalTime();

        var shares = await _shareRepository.GetAcceptedByCustomerAsync(customerId);
        var sharedIds = shares.Select(s => s.WalletId).ToHashSet();

        var wallets = await _syncRepository.GetChangedWalletsAsync(customerId, since, PageSize);
        var transactions = await _syncRepository.GetChangedTransactionsAsync(customerId, since, PageSize);
        var categories = await _syncRepository.GetChangedCategoriesAsync(customerId, since, PageSize);
        var budgets = await _syncRepository.GetChangedBudgetsAsync(customerId, since, PageSize);

        var creatorName = await TransactionCreators.NamesForAsync(
            transactions, customerId, _customerRepository);

        var truncated = wallets.Count == PageSize
            || transactions.Count == PageSize
            || categories.Count == PageSize
            || budgets.Count == PageSize;

        var result = new SyncChangesDto
        {
            Since = since,
            HasMore = truncated,
            SharedWallets = shares.Select(MapShare).ToList(),
            Wallets = wallets.Select(w => Item(w, MapWallet(w, customerId))).ToList(),
            Transactions = transactions
                .Select(t => Item(t, MapTransaction(t, creatorName(t)), HasLeftView(t, customerId, sharedIds)))
                .ToList(),
            Categories = categories.Select(c => Item(c, MapCategory(c, customerId))).ToList(),
            Budgets = budgets.Select(b => Item(b, MapBudget(b))).ToList(),
        };

        // Bị cắt bớt thì tuyệt đối không đẩy con trỏ tới hiện tại — phần chưa gửi nằm
        // sau mốc của bản ghi cuối cùng, đẩy tới đây là mất chúng vĩnh viễn. Lùi con trỏ
        // về bản ghi cuối cùng đã gửi, client hỏi tiếp từ đó.
        result.ServerTime = truncated
            ? NextCursor(result.Wallets, result.Transactions, result.Categories, result.Budgets)
            : serverTime;

        return result;
    }

    /// <summary>
    /// Chỉ những loại bị cắt mới giữ con trỏ lại; loại đã gửi hết thì không còn gì phía sau.
    ///
    /// Trước đây lấy mốc **nhỏ nhất** của cả gói, tức bản ghi đầu tiên, nên mỗi lượt con
    /// trỏ chỉ nhích đúng một bản ghi: sổ vài nghìn giao dịch không bao giờ tải hết.
    /// </summary>
    private static DateTime NextCursor(params List<SyncItemDto<object>>[] lists) =>
        lists.Where(list => list.Count == PageSize).Min(LastSafeStamp);

    /// <summary>
    /// Lùi về trước nhóm bản ghi cuối cùng có cùng mốc: chúng có thể bị cắt làm đôi, mà lượt
    /// sau hỏi "lớn hơn mốc này" nên nửa còn lại sẽ mất. Gửi lặp vài bản ghi thì vô hại.
    /// </summary>
    private static DateTime LastSafeStamp(List<SyncItemDto<object>> list)
    {
        var last = list[^1].UpdatedAt;
        var earlier = list.Where(i => i.UpdatedAt < last).ToList();

        return earlier.Count == 0 ? last : earlier[^1].UpdatedAt;
    }

    /// <summary>
    /// Bản ghi đã xoá gửi xuống với phần dữ liệu để trống: client chỉ cần biết id và
    /// việc nó đã bị xoá, còn nội dung thì không dùng vào đâu nữa.
    /// </summary>
    private static SyncItemDto<object> Item(ISyncable entity, object data, bool leftView = false)
    {
        var deleted = entity.DeletedAt.HasValue || leftView;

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

    /// <summary>
    /// Giao dịch đã chuyển sang ví mà người này không được xem. Với họ thì nó biến mất, nên
    /// gửi bia mộ — và không để lộ nội dung của ví kia.
    /// </summary>
    private static bool HasLeftView(Transaction t, Guid viewerId, HashSet<Guid> sharedIds) =>
        t.MovedFromWalletId.HasValue && t.Wallet?.CustomerId != viewerId && !sharedIds.Contains(t.WalletId);

    private static SharedWalletSyncDto MapShare(WalletShare s) => new()
    {
        WalletId = s.WalletId,
        OwnerId = s.Wallet!.CustomerId,
        OwnerName = s.Wallet.Customer?.FullName ?? string.Empty,
        Permission = (int)s.Permission,
    };

    private static WalletSyncDto MapWallet(Wallet w, Guid viewerId) => new()
    {
        Name = w.Name,
        InitialBalance = w.InitialBalance,
        Currency = w.Currency,
        WalletType = (int)w.WalletType,
        BankName = w.BankName,
        Note = w.Note,
        Color = w.Color,
        // Ví của người khác không phải ví mặc định của mình, cũng không cộng vào tổng của mình.
        IsDefault = w.IsDefault && w.CustomerId == viewerId,
        IsActive = w.IsActive,
        ExcludeFromTotal = w.ExcludeFromTotal || w.CustomerId != viewerId,
        CreatedAt = w.CreatedAt,
        TargetAmount = w.TargetAmount,
        TargetDate = w.TargetDate,
        CreditLimit = w.CreditLimit,
        StatementDay = w.StatementDay,
        PaymentDueDay = w.PaymentDueDay,
        // Thứ tự là của chủ ví, người được chia sẻ có danh sách ví khác.
        SortOrder = w.CustomerId == viewerId ? w.SortOrder : null,
        HiddenCategoryIds = w.HiddenCategoryIds,
    };

    private static TransactionSyncDto MapTransaction(Transaction t, string? createdByName) => new()
    {
        WalletId = t.WalletId,
        CategoryId = t.CategoryId,
        Description = t.Description,
        Amount = t.Amount,
        TransactionType = (int)t.TransactionType,
        TransactionDate = t.TransactionDate,
        Note = t.Note,
        Counterparty = t.Counterparty,
        DueDate = t.DueDate,
        ExcludeFromReport = t.ExcludeFromReport,
        EventId = t.EventId,
        PhotoIds = t.PhotoIds,
        TransferGroupId = t.TransferGroupId,
        CounterWalletId = t.CounterWalletId,
        IsRecurring = t.RecurringRuleId.HasValue,
        CreatedByName = createdByName,
        CreatedAt = t.CreatedAt,
    };

    private static CategorySyncDto MapCategory(Category c, Guid viewerId) => new()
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
        OwnerId = c.CustomerId == viewerId ? null : c.CustomerId,
        CreatedAt = c.CreatedAt,
    };

    private static BudgetSyncDto MapBudget(Budget b) => new()
    {
        Name = b.Name,
        WalletId = b.WalletId,
        CategoryId = b.CategoryId,
        ExtraCategoryIds = b.ExtraCategoryIds,
        IsRemaining = b.IsRemaining,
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
