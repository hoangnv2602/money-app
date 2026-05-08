using Api.Src.Application.BookTransaction.DTOs;
using Api.Src.Application.BookTransaction.Services;
using Api.Src.Infrastructure.Auth;
using Api.Shared.Application.Common;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Api.Src.HttpApi.Host.Controllers;

[ApiController]
[Route("api/book-transactions")]
[Authorize]
[RequirePermission("book_transactions.view")]
public class BookTransactionsController : ControllerBase
{
    private readonly IBookTransactionService _transactionService;

    public BookTransactionsController(IBookTransactionService transactionService)
    {
        _transactionService = transactionService;
    }

    /// <summary>
    /// Get all transactions with pagination and filters
    /// </summary>
    [HttpGet]
    [ProducesResponseType(typeof(ApiResponse<BookTransactionPagedResult>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetAll(
        [FromQuery] int page = 1, 
        [FromQuery] int pageSize = 10,
        [FromQuery] int? bookId = null,
        [FromQuery] int? customerId = null,
        [FromQuery] DateTime? fromDate = null,
        [FromQuery] DateTime? toDate = null,
        [FromQuery] string? search = null,
        CancellationToken ct = default)
    {
        var result = await _transactionService.GetAllAsync(page, pageSize, bookId, customerId, fromDate, toDate, search, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<BookTransactionPagedResult>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Get transaction by ID
    /// </summary>
    [HttpGet("{id}")]
    [ProducesResponseType(typeof(ApiResponse<BookTransactionDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetById(int id, CancellationToken ct)
    {
        var result = await _transactionService.GetByIdAsync(id, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<BookTransactionDto>.Ok(result.Value))
            : NotFound(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Get transactions by book ID
    /// </summary>
    [HttpGet("book/{bookId}")]
    [ProducesResponseType(typeof(ApiResponse<IEnumerable<BookTransactionDto>>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetByBookId(int bookId, CancellationToken ct)
    {
        var result = await _transactionService.GetByBookIdAsync(bookId, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<IEnumerable<BookTransactionDto>>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Create new transaction
    /// </summary>
    [HttpPost]
    [RequirePermission("book_transactions.edit")]
    [ProducesResponseType(typeof(ApiResponse<BookTransactionDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> Create([FromBody] CreateBookTransactionRequest request, CancellationToken ct)
    {
        if (!ModelState.IsValid)
        {
            return BadRequest(ApiResponse.Fail("Validation failed", "VALIDATION_ERROR"));
        }

        var result = await _transactionService.CreateAsync(request, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<BookTransactionDto>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Update transaction
    /// </summary>
    [HttpPut("{id}")]
    [RequirePermission("book_transactions.edit")]
    [ProducesResponseType(typeof(ApiResponse<BookTransactionDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> Update(int id, [FromBody] UpdateBookTransactionRequest request, CancellationToken ct)
    {
        var result = await _transactionService.UpdateAsync(id, request, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<BookTransactionDto>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Delete transaction
    /// </summary>
    [HttpDelete("{id}")]
    [RequirePermission("book_transactions.delete")]
    [ProducesResponseType(typeof(ApiResponse), StatusCodes.Status200OK)]
    public async Task<IActionResult> Delete(int id, CancellationToken ct)
    {
        var result = await _transactionService.DeleteAsync(id, ct);
        return result.IsSuccess
            ? Ok(ApiResponse.Ok())
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }
}