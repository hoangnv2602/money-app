namespace DDD.WalletShares;

public interface IWalletShareRepository
{
    /// <summary>Kèm ví, chủ ví và người đã đồng ý.</summary>
    Task<WalletShare?> GetByIdAsync(Guid id);

    /// <summary>Quyền của một người trên ví của người khác; null khi chưa đồng ý hoặc không được mời.</summary>
    Task<WalletSharePermission?> GetPermissionAsync(Guid walletId, Guid customerId);

    /// <summary>Mọi lời mời và người dùng chung của một ví, cũ nhất trước.</summary>
    Task<IReadOnlyList<WalletShare>> GetByWalletAsync(Guid walletId);

    Task<WalletShare?> GetAcceptedAsync(Guid walletId, Guid customerId);

    /// <summary>Những ví người khác chia sẻ mà người này đã đồng ý, kèm ví và chủ ví.</summary>
    Task<IReadOnlyList<WalletShare>> GetAcceptedByCustomerAsync(Guid customerId);

    /// <summary>Lời mời đang chờ gửi tới một email, kèm ví và chủ ví.</summary>
    Task<IReadOnlyList<WalletShare>> GetPendingByEmailAsync(string normalizedEmail);

    /// <summary>Ví này đã có người khác dùng chung hay chưa.</summary>
    Task<bool> HasMembersAsync(Guid walletId);

    Task AddAsync(WalletShare share);
    Task UpdateAsync(WalletShare share);
    Task DeleteAsync(WalletShare share);
}
