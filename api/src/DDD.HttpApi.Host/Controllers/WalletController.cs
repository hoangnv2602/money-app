using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using DDD.Application.Wallet;
using DDD.Application.Contracts.Wallet;

namespace DDD.HttpApi.Host.Controllers;

[ApiController]
[Route("api/wallets")]
[Authorize]
public class WalletController : BaseApiController
{
    private readonly IWalletService _walletService;

    public WalletController(IWalletService walletService)
    {
        _walletService = walletService;
    }

    /// <summary>
    /// Ví của chính người đang đăng nhập. App dùng route này để khỏi phải tự biết
    /// customerId của mình — id lấy từ token, không nhận từ URL.
    /// </summary>
    [HttpGet]
    public async Task<ActionResult<List<WalletDto>>> GetMine()
    {
        return Ok(await _walletService.GetByCustomerIdAsync(CurrentCustomerId));
    }

    /// <summary>Ví của một khách hàng bất kỳ — dành cho web admin.</summary>
    [HttpGet("customer/{customerId:guid}")]
    public async Task<ActionResult<List<WalletDto>>> GetByCustomerId(Guid customerId)
    {
        var wallets = await _walletService.GetByCustomerIdAsync(customerId);
        return Ok(wallets);
    }

    /// <summary>Tổng số dư của tôi, tách theo loại tiền.</summary>
    [HttpGet("summary")]
    public async Task<ActionResult<WalletSummaryDto>> GetSummary()
    {
        return Ok(await _walletService.GetSummaryAsync(CurrentCustomerId));
    }

    [HttpGet("{id:guid}")]
    public async Task<ActionResult<WalletDto>> GetById(Guid id)
    {
        var wallet = await _walletService.GetByIdAsync(id);
        if (wallet == null) return NotFound();
        return Ok(wallet);
    }

    [HttpPost]
    public async Task<ActionResult<WalletDto>> Create([FromBody] CreateWalletRequest request)
    {
        var wallet = await _walletService.CreateAsync(CurrentCustomerId, request);
        return CreatedAtAction(nameof(GetById), new { id = wallet.Id }, wallet);
    }

    [HttpPut("{id:guid}")]
    public async Task<ActionResult<WalletDto>> Update(Guid id, [FromBody] UpdateWalletRequest request)
    {
        try
        {
            var wallet = await _walletService.UpdateAsync(id, request);
            return Ok(wallet);
        }
        catch (InvalidOperationException)
        {
            return NotFound();
        }
    }

    [HttpDelete("{id:guid}")]
    public async Task<IActionResult> Delete(Guid id)
    {
        await _walletService.DeleteAsync(id);
        return NoContent();
    }
}