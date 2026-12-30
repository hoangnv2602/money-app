using DDD.HttpApi;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace DDD.WalletShares;

/// <summary>Chia sẻ ví: chủ ví mời bằng email, người được mời đồng ý thì mới thấy ví.</summary>
[ApiController]
[Authorize]
public class WalletShareController : BaseApiController
{
    private readonly IWalletShareService _shareService;

    public WalletShareController(IWalletShareService shareService)
    {
        _shareService = shareService;
    }

    /// <summary>Những người đã được mời vào ví — chỉ chủ ví xem được.</summary>
    [HttpGet("api/wallets/{walletId:guid}/shares")]
    public async Task<ActionResult<List<WalletShareDto>>> GetByWallet(Guid walletId)
    {
        return Ok(await _shareService.GetByWalletAsync(walletId));
    }

    [HttpPost("api/wallets/{walletId:guid}/shares")]
    public async Task<ActionResult<WalletShareDto>> Invite(
        Guid walletId, [FromBody] CreateWalletShareRequest request)
    {
        return Ok(await _shareService.InviteAsync(walletId, request));
    }

    /// <summary>Tự rời ví người khác đã chia sẻ cho mình.</summary>
    [HttpDelete("api/wallets/{walletId:guid}/shares/mine")]
    public async Task<IActionResult> Leave(Guid walletId)
    {
        await _shareService.LeaveAsync(walletId);
        return NoContent();
    }

    [HttpPut("api/wallet-shares/{id:guid}")]
    public async Task<ActionResult<WalletShareDto>> UpdatePermission(
        Guid id, [FromBody] UpdateWalletShareRequest request)
    {
        return Ok(await _shareService.UpdatePermissionAsync(id, request));
    }

    /// <summary>Chủ ví gỡ người, hoặc người được mời từ chối lời mời.</summary>
    [HttpDelete("api/wallet-shares/{id:guid}")]
    public async Task<IActionResult> Delete(Guid id)
    {
        await _shareService.DeleteAsync(id);
        return NoContent();
    }

    /// <summary>Lời mời đang chờ tôi trả lời.</summary>
    [HttpGet("api/wallet-shares/invitations")]
    public async Task<ActionResult<List<WalletInvitationDto>>> GetMyInvitations()
    {
        return Ok(await _shareService.GetMyInvitationsAsync());
    }

    [HttpPost("api/wallet-shares/{id:guid}/accept")]
    public async Task<IActionResult> Accept(Guid id)
    {
        await _shareService.AcceptAsync(id);
        return NoContent();
    }
}
