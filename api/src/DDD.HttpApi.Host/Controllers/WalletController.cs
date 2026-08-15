using Microsoft.AspNetCore.Mvc;
using DDD.Application.Wallet;
using DDD.Application.Contracts.Wallet;

namespace DDD.HttpApi.Host.Controllers;

[ApiController]
[Route("api/wallets")]
public class WalletController : ControllerBase
{
    private readonly WalletService _walletService;

    public WalletController(WalletService walletService)
    {
        _walletService = walletService;
    }

    [HttpGet("customer/{customerId}")]
    public async Task<ActionResult<List<WalletDto>>> GetByCustomerId(Guid customerId)
    {
        var wallets = await _walletService.GetByCustomerIdAsync(customerId);
        return Ok(wallets);
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<WalletDto>> GetById(Guid id)
    {
        var wallet = await _walletService.GetByIdAsync(id);
        if (wallet == null) return NotFound();
        return Ok(wallet);
    }

    [HttpPost]
    public async Task<ActionResult<WalletDto>> Create(Guid customerId, [FromBody] CreateWalletRequest request)
    {
        var wallet = await _walletService.CreateAsync(customerId, request);
        return CreatedAtAction(nameof(GetById), new { id = wallet.Id }, wallet);
    }

    [HttpPut("{id}")]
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

    [HttpDelete("{id}")]
    public async Task<IActionResult> Delete(Guid id)
    {
        await _walletService.DeleteAsync(id);
        return NoContent();
    }
}