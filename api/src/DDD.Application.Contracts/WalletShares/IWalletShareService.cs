using DDD.Exceptions;

namespace DDD.WalletShares;

public interface IWalletShareService
{
    /// <summary>Những người đã được mời vào một ví của mình.</summary>
    /// <exception cref="ForbiddenAccessException">Không phải chủ ví.</exception>
    Task<List<WalletShareDto>> GetByWalletAsync(Guid walletId);

    /// <summary>Mời một email vào ví và gửi mail báo.</summary>
    /// <exception cref="ForbiddenAccessException">Không phải chủ ví.</exception>
    /// <exception cref="ArgumentException">Email sai, tự mời mình, đã mời rồi, hoặc ví đã đủ người.</exception>
    Task<WalletShareDto> InviteAsync(Guid walletId, CreateWalletShareRequest request);

    /// <exception cref="ForbiddenAccessException">Không phải chủ ví.</exception>
    /// <exception cref="KeyNotFoundException">Lời mời không còn.</exception>
    Task<WalletShareDto> UpdatePermissionAsync(Guid shareId, UpdateWalletShareRequest request);

    /// <summary>Chủ ví gỡ người, hoặc người được mời từ chối.</summary>
    /// <exception cref="ForbiddenAccessException">Không phải chủ ví, cũng không phải người được mời.</exception>
    /// <exception cref="KeyNotFoundException">Lời mời không còn.</exception>
    Task DeleteAsync(Guid shareId);

    /// <summary>Lời mời đang chờ mình trả lời.</summary>
    Task<List<WalletInvitationDto>> GetMyInvitationsAsync();

    /// <exception cref="ForbiddenAccessException">Lời mời gửi cho email khác.</exception>
    /// <exception cref="KeyNotFoundException">Lời mời không còn.</exception>
    Task AcceptAsync(Guid shareId);

    /// <summary>Tự rời một ví người khác đã chia sẻ cho mình.</summary>
    /// <exception cref="KeyNotFoundException">Mình không dùng chung ví này.</exception>
    Task LeaveAsync(Guid walletId);
}
