using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using DDD.Application.Book;
using DDD.Application.Contracts.Book;
using DDD.Application.Contracts.Common;

namespace DDD.HttpApi.Host.Controllers;

[ApiController]
[Route("api/books")]
[Authorize]
public class BookController : BaseApiController
{
    private readonly IBookService _bookService;

    public BookController(IBookService bookService)
    {
        _bookService = bookService;
    }

    [HttpGet("customer/{customerId}")]
    public async Task<ActionResult<List<BookDto>>> GetByCustomerId(Guid customerId)
    {
        var books = await _bookService.GetByCustomerIdAsync(customerId);
        return Ok(books);
    }

    [HttpGet]
    public async Task<ActionResult<PagedResult<BookDto>>> GetAll([FromQuery] int page = 1, [FromQuery] int pageSize = 10, [FromQuery] string? search = null)
    {
        var (items, total) = await _bookService.GetAllAsync(page, pageSize, search);
        return Ok(new PagedResult<BookDto>(items.ToList(), page, pageSize, total));
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<BookDto>> GetById(Guid id)
    {
        var book = await _bookService.GetByIdAsync(id);
        if (book == null) return NotFound();
        return Ok(book);
    }

    [HttpPost]
    public async Task<ActionResult<BookDto>> Create([FromBody] CreateBookRequest request)
    {
        var book = await _bookService.CreateAsync(CurrentCustomerId, request);
        return CreatedAtAction(nameof(GetById), new { id = book.Id }, book);
    }

    [HttpPut("{id}")]
    public async Task<ActionResult<BookDto>> Update(Guid id, [FromBody] UpdateBookRequest request)
    {
        try
        {
            var book = await _bookService.UpdateAsync(id, request);
            return Ok(book);
        }
        catch (InvalidOperationException)
        {
            return NotFound();
        }
    }

    [HttpDelete("{id}")]
    public async Task<IActionResult> Delete(Guid id)
    {
        await _bookService.DeleteAsync(id);
        return NoContent();
    }

    // Transactions
    [HttpGet("{bookId}/transactions")]
    public async Task<ActionResult<List<BookTransactionDto>>> GetTransactions(Guid bookId)
    {
        var transactions = await _bookService.GetTransactionsByBookIdAsync(bookId);
        return Ok(transactions);
    }

    [HttpGet("{bookId}/transactions/date-range")]
    public async Task<ActionResult<List<BookTransactionDto>>> GetTransactionsByDateRange(
        Guid bookId, DateTime startDate, DateTime endDate)
    {
        var transactions = await _bookService.GetTransactionsByDateRangeAsync(bookId, startDate, endDate);
        return Ok(transactions);
    }

    [HttpPost("transactions")]
    public async Task<ActionResult<BookTransactionDto>> CreateTransaction([FromBody] CreateBookTransactionRequest request)
    {
        var transaction = await _bookService.CreateTransactionAsync(request);
        return Created("", transaction);
    }

    [HttpPut("transactions/{id}")]
    public async Task<ActionResult<BookTransactionDto>> UpdateTransaction(Guid id, [FromBody] UpdateBookTransactionRequest request)
    {
        try
        {
            var transaction = await _bookService.UpdateTransactionAsync(id, request);
            return Ok(transaction);
        }
        catch (InvalidOperationException)
        {
            return NotFound();
        }
    }

    [HttpDelete("transactions/{id}")]
    public async Task<IActionResult> DeleteTransaction(Guid id)
    {
        await _bookService.DeleteTransactionAsync(id);
        return NoContent();
    }
}