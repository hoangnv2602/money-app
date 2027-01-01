using DDD.Abstractions;
using DDD.AdminUsers;
using DDD.Customers;
using DDD.Exceptions;
using DDD.Localization;
using DDD.Transactions;
using DDD.Wallets;
using DDD.WalletShares;

namespace DDD.Common;

/// <summary>
/// Checks that the customer behind the current request actually owns the resource being
/// touched. Admins bypass the checks — the web admin manages every customer's data.
/// </summary>
public class ResourceGuard
{
    private readonly ICurrentUser _currentUser;
    private readonly IWalletRepository _walletRepository;
    private readonly IWalletShareRepository _shareRepository;

    public ResourceGuard(
        ICurrentUser currentUser,
        IWalletRepository walletRepository,
        IWalletShareRepository shareRepository)
    {
        _currentUser = currentUser;
        _walletRepository = walletRepository;
        _shareRepository = shareRepository;
    }

    /// <summary>Customer id of the caller. Admin tokens have none, so this throws for them.</summary>
    public Guid RequireCustomerId()
    {
        return _currentUser.CustomerId
            ?? throw new ForbiddenAccessException(Lang.Pick(
                "Chức năng này chỉ dành cho tài khoản người dùng.",
                "This feature is only for customer accounts."));
    }

    /// <summary>Người đang xem; null với admin.</summary>
    public Guid? ViewerId => _currentUser.CustomerId;

    /// <summary>Máy đang gọi; null khi app cũ chưa gửi.</summary>
    public string? ViewerDeviceId => _currentUser.DeviceId;

    /// <summary>Múi giờ để cắt ngày trong request này.</summary>
    public DayZone Zone => DayZone.Of(_currentUser.TimeZone);

    /// <summary>Null khi client không gửi; khác với <see cref="Zone"/>, không tự đoán.</summary>
    public string? ReportedTimeZone => _currentUser.TimeZone;

    /// <summary>Null khi client không gửi.</summary>
    public string? ReportedLanguage => _currentUser.Language;

    public bool IsAdmin => _currentUser.IsAdmin;

    /// <summary>
    /// Scope used when reading data that mixes shared rows with per-customer rows
    /// (categories). Null means "no scoping" — the web admin sees every row.
    /// </summary>
    public Guid? CustomerScope => _currentUser.IsAdmin ? null : RequireCustomerId();

    /// <summary>Catalog data (plans, categories) may only be changed by the web admin.</summary>
    public void EnsureAdmin()
    {
        if (!_currentUser.IsAdmin)
            throw new ForbiddenAccessException(Lang.Pick("Việc này cần tài khoản quản trị.", "This needs an admin account."));
    }

    public void EnsureCustomer(Guid customerId)
    {
        if (_currentUser.IsAdmin) return;

        if (_currentUser.CustomerId != customerId)
            throw new ForbiddenAccessException();
    }

    /// <summary>
    /// Chỉ chủ ví. Người được chia sẻ **không** qua được cửa này: sửa ví, xoá ví, chuyển
    /// tiền, ngân sách, định kỳ đều là việc của chủ ví.
    /// </summary>
    public async Task EnsureWalletAsync(Guid walletId)
    {
        if (_currentUser.IsAdmin) return;

        var wallet = await _walletRepository.GetByIdAsync(walletId)
            ?? throw new KeyNotFoundException(Lang.Pick("Không tìm thấy ví.", "Wallet not found."));

        if (wallet.CustomerId != _currentUser.CustomerId)
            throw new ForbiddenAccessException();
    }

    /// <summary>Chủ ví hoặc người được chia sẻ, quyền nào cũng được.</summary>
    public async Task<Wallet> RequireViewableWalletAsync(Guid walletId)
    {
        var (wallet, permission) = await LoadAccessAsync(walletId);
        return permission.HasValue ? wallet : throw new ForbiddenAccessException();
    }

    /// <summary>Chủ ví hoặc người được chia sẻ quyền ghi giao dịch.</summary>
    public async Task<Wallet> RequireWritableWalletAsync(Guid walletId)
    {
        var (wallet, permission) = await LoadAccessAsync(walletId);

        return permission switch
        {
            WalletSharePermission.Write => wallet,
            WalletSharePermission.View => throw new ForbiddenAccessException(Lang.Pick(
                "Bạn chỉ được xem ví này.",
                "You can only view this wallet.")),
            _ => throw new ForbiddenAccessException()
        };
    }

    /// <summary>
    /// Chủ ví sửa được mọi giao dịch trong ví của mình. Người được chia sẻ chỉ động vào
    /// giao dịch do chính họ ghi, không sửa được sổ sách của người khác.
    /// </summary>
    public async Task<Wallet> RequireEditableTransactionAsync(Transaction transaction)
    {
        var wallet = await RequireWritableWalletAsync(transaction.WalletId);

        if (!Owns(wallet) && (transaction.CreatedByCustomerId ?? wallet.CustomerId) != ViewerId)
            throw new ForbiddenAccessException(Lang.Pick(
                "Bạn chỉ sửa, xoá được giao dịch do chính mình ghi.",
                "You can only edit or delete transactions you recorded."));

        return wallet;
    }

    public bool Owns(Wallet wallet) => _currentUser.IsAdmin || wallet.CustomerId == _currentUser.CustomerId;

    private async Task<(Wallet, WalletSharePermission?)> LoadAccessAsync(Guid walletId)
    {
        var wallet = await _walletRepository.GetByIdAsync(walletId)
            ?? throw new KeyNotFoundException(Lang.Pick("Không tìm thấy ví.", "Wallet not found."));

        if (Owns(wallet)) return (wallet, WalletSharePermission.Write);
        if (_currentUser.CustomerId is not { } viewerId) return (wallet, null);

        return (wallet, await _shareRepository.GetPermissionAsync(walletId, viewerId));
    }
}
