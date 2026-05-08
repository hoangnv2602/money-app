using Api.Src.Application.Book.DTOs;
using Api.Src.Application.Book.Services;
using Api.Src.Infrastructure.Auth;
using Api.Shared.Application.Common;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Api.Src.HttpApi.Host.Controllers;

[ApiController]
[Route("api/books")]
[Authorize]
[RequirePermission("books.view")]
public class BooksController : ControllerBase
{
    private readonly IBookService _bookService;

    public BooksController(IBookService bookService)
    {
        _bookService = bookService;
    }

    /// <summary>
    /// Get all books with pagination
    /// </summary>
    [HttpGet]
    [ProducesResponseType(typeof(ApiResponse<BookPagedResult>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetAll(
        [FromQuery] int page = 1, 
        [FromQuery] int pageSize = 10, 
        [FromQuery] string? search = null,
        CancellationToken ct = default)
    {
        var result = await _bookService.GetAllAsync(page, pageSize, search, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<BookPagedResult>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Get book by ID
    /// </summary>
    [HttpGet("{id}")]
    [ProducesResponseType(typeof(ApiResponse<BookDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetById(int id, CancellationToken ct)
    {
        var result = await _bookService.GetByIdAsync(id, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<BookDto>.Ok(result.Value))
            : NotFound(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Create new book
    /// </summary>
    [HttpPost]
    [RequirePermission("books.edit")]
    [ProducesResponseType(typeof(ApiResponse<BookDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> Create([FromBody] CreateBookWithCustomerRequest request, CancellationToken ct)
    {
        if (!ModelState.IsValid)
        {
            return BadRequest(ApiResponse.Fail("Validation failed", "VALIDATION_ERROR"));
        }

        var result = await _bookService.CreateAsync(request.CustomerId, request, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<BookDto>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Update book
    /// </summary>
    [HttpPut("{id}")]
    [RequirePermission("books.edit")]
    [ProducesResponseType(typeof(ApiResponse<BookDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> Update(int id, [FromBody] UpdateBookRequest request, CancellationToken ct)
    {
        var result = await _bookService.UpdateAsync(id, request, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<BookDto>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Delete book
    /// </summary>
    [HttpDelete("{id}")]
    [RequirePermission("books.delete")]
    [ProducesResponseType(typeof(ApiResponse), StatusCodes.Status200OK)]
    public async Task<IActionResult> Delete(int id, CancellationToken ct)
    {
        var result = await _bookService.DeleteAsync(id, ct);
        return result.IsSuccess
            ? Ok(ApiResponse.Ok())
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Set book active status
    /// </summary>
    [HttpPut("{id}/active")]
    [RequirePermission("books.edit")]
    [ProducesResponseType(typeof(ApiResponse), StatusCodes.Status200OK)]
    public async Task<IActionResult> SetActive(int id, [FromBody] BookSetActiveRequest request, CancellationToken ct)
    {
        var result = await _bookService.SetActiveAsync(id, request.IsActive, ct);
        return result.IsSuccess
            ? Ok(ApiResponse.Ok())
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }
}

public class CreateBookWithCustomerRequest : CreateBookRequest
{
    public int CustomerId { get; set; }
}

public class BookSetActiveRequest
{
    public bool IsActive { get; set; }
}