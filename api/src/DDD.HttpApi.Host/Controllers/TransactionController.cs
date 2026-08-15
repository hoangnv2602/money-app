using Microsoft.AspNetCore.Mvc;
using DDD.Application.Transaction;
using DDD.Application.Contracts.Transaction;

namespace DDD.HttpApi.Host.Controllers;

[ApiController]
[Route("api/transactions")]
public class TransactionController : ControllerBase
{
    private readonly ITransactionService _transactionService;

    public TransactionController(ITransactionService transactionService)
    {
        _transactionService = transactionService;
    }

    [HttpGet("book/{bookId}")]
    public async Task<ActionResult<List<TransactionDto>>> GetByBookId(
        Guid bookId,
        [FromQuery] DateTime? startDate,
        [FromQuery] DateTime? endDate)
    {
        List<TransactionDto> transactions;
        if (startDate.HasValue && endDate.HasValue)
        {
            transactions = await _transactionService.GetByDateRangeAsync(bookId, startDate.Value, endDate.Value);
        }
        else
        {
            transactions = await _transactionService.GetByBookIdAsync(bookId);
        }
        return Ok(transactions);
    }

    [HttpGet("wallet/{walletId}")]
    public async Task<ActionResult<List<TransactionDto>>> GetByWalletId(Guid walletId)
    {
        var transactions = await _transactionService.GetByWalletIdAsync(walletId);
        return Ok(transactions);
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<TransactionDto>> GetById(Guid id)
    {
        var transaction = await _transactionService.GetByIdAsync(id);
        if (transaction == null) return NotFound();
        return Ok(transaction);
    }

    [HttpPost]
    public async Task<ActionResult<TransactionDto>> Create([FromBody] CreateTransactionRequest request)
    {
        var transaction = await _transactionService.CreateAsync(request);
        return CreatedAtAction(nameof(GetById), new { id = transaction.Id }, transaction);
    }

    [HttpPut("{id}")]
    public async Task<ActionResult<TransactionDto>> Update(Guid id, [FromBody] UpdateTransactionRequest request)
    {
        try
        {
            var transaction = await _transactionService.UpdateAsync(id, request);
            return Ok(transaction);
        }
        catch (InvalidOperationException)
        {
            return NotFound();
        }
    }

    [HttpDelete("{id}")]
    public async Task<IActionResult> Delete(Guid id)
    {
        await _transactionService.DeleteAsync(id);
        return NoContent();
    }
}