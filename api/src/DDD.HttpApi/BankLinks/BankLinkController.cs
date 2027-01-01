using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace DDD.BankLinks;

[ApiController]
[Route("api/bank-links")]
[Authorize]
public class BankLinkController : ControllerBase
{
    private readonly IBankLinkService _links;

    public BankLinkController(IBankLinkService links)
    {
        _links = links;
    }

    [HttpGet]
    public async Task<ActionResult<List<BankLinkDto>>> GetMine() => Ok(await _links.GetMineAsync());

    [HttpPut("{walletId:guid}")]
    public async Task<ActionResult<BankLinkDto>> Connect(Guid walletId) => Ok(await _links.ConnectAsync(walletId));

    [HttpDelete("{walletId:guid}")]
    public async Task<IActionResult> Disconnect(Guid walletId)
    {
        await _links.DisconnectAsync(walletId);
        return NoContent();
    }

    [HttpGet("transactions")]
    public async Task<ActionResult<List<BankTransactionDto>>> GetPending() => Ok(await _links.GetPendingAsync());

    [HttpPost("transactions/{id:guid}/handled")]
    public async Task<IActionResult> MarkHandled(Guid id)
    {
        await _links.MarkHandledAsync(id);
        return NoContent();
    }

    /// <summary>SePay đòi mã 200 và "success": true trong body; lớp vỏ response của API đã có sẵn trường đó.</summary>
    [HttpPost("sepay")]
    [AllowAnonymous]
    [RequestSizeLimit(64 * 1024)]
    public async Task<IActionResult> Receive([FromBody] SepayWebhookRequest request)
    {
        await _links.ReceiveInternalAsync(Request.Headers.Authorization, request);
        return Ok(new { });
    }
}
