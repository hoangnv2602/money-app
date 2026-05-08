using Api.Src.Application.Book.DTOs;
using Api.Src.Domain.Interfaces.Repositories;
using Api.Shared.Application.Common;
using BookEntity = Api.Src.Domain.Entities.Book;

namespace Api.Src.Application.Book.Services;

public interface IBookService
{
    Task<Result<BookDto>> CreateAsync(int customerId, CreateBookRequest request, CancellationToken ct = default);
    Task<Result<BookDto>> UpdateAsync(int id, UpdateBookRequest request, CancellationToken ct = default);
    Task<Result<BookPagedResult>> GetAllAsync(int page, int pageSize, string? search, CancellationToken ct = default);
    Task<Result<BookDto>> GetByIdAsync(int id, CancellationToken ct = default);
    Task<Result<IEnumerable<BookDto>>> GetByCustomerIdAsync(int customerId, CancellationToken ct = default);
    Task<Result> DeleteAsync(int id, CancellationToken ct = default);
    Task<Result> SetActiveAsync(int id, bool isActive, CancellationToken ct = default);
}

public class BookService : IBookService
{
    private readonly IBookRepository _bookRepository;
    private readonly ICustomerRepository _customerRepository;

    public BookService(IBookRepository bookRepository, ICustomerRepository customerRepository)
    {
        _bookRepository = bookRepository;
        _customerRepository = customerRepository;
    }

    public async Task<Result<BookDto>> CreateAsync(int customerId, CreateBookRequest request, CancellationToken ct = default)
    {
        // Validate customer exists
        var customer = await _customerRepository.GetByIdAsync(customerId, ct);
        if (customer == null)
        {
            return Result<BookDto>.Failure("Customer không tìm thấy", "CUSTOMER_NOT_FOUND");
        }

        var book = new BookEntity
        {
            CustomerId = customerId,
            Name = request.Name,
            Description = request.Description,
            Icon = request.Icon,
            Color = request.Color,
            BookType = request.BookType.ToUpper(),
            IsDefault = false,
            IsActive = true,
            TotalSpent = 0,
            TotalIncome = 0,
            CreationTime = DateTime.UtcNow
        };

        await _bookRepository.AddAsync(book, ct);

        return Result<BookDto>.Success(MapToDto(book, customer.FullName));
    }

    public async Task<Result<BookDto>> UpdateAsync(int id, UpdateBookRequest request, CancellationToken ct = default)
    {
        var book = await _bookRepository.GetByIdAsync(id, ct);
        if (book == null)
        {
            return Result<BookDto>.Failure("Book không tìm thấy", "NOT_FOUND");
        }

        if (!string.IsNullOrEmpty(request.Name))
            book.Name = request.Name;
        if (request.Description != null)
            book.Description = request.Description;
        if (!string.IsNullOrEmpty(request.Icon))
            book.Icon = request.Icon;
        if (!string.IsNullOrEmpty(request.Color))
            book.Color = request.Color;
        if (!string.IsNullOrEmpty(request.BookType))
            book.BookType = request.BookType.ToUpper();
        if (request.IsActive.HasValue)
            book.IsActive = request.IsActive.Value;

        await _bookRepository.UpdateAsync(book, ct);

        return Result<BookDto>.Success(MapToDto(book, book.Customer?.FullName ?? ""));
    }

    public async Task<Result<BookPagedResult>> GetAllAsync(
        int page, int pageSize, string? search, CancellationToken ct = default)
    {
        var (books, total) = await _bookRepository.GetAllAsync(page, pageSize, search, ct);

        return Result<BookPagedResult>.Success(new BookPagedResult
        {
            Books = books.Select(b => MapToDto(b, b.Customer?.FullName ?? "")),
            Total = total,
            Page = page,
            PageSize = pageSize
        });
    }

    public async Task<Result<BookDto>> GetByIdAsync(int id, CancellationToken ct = default)
    {
        var book = await _bookRepository.GetByIdAsync(id, ct);
        if (book == null)
        {
            return Result<BookDto>.Failure("Book không tìm thấy", "NOT_FOUND");
        }

        return Result<BookDto>.Success(MapToDto(book, book.Customer?.FullName ?? ""));
    }

    public async Task<Result<IEnumerable<BookDto>>> GetByCustomerIdAsync(int customerId, CancellationToken ct = default)
    {
        var books = await _bookRepository.GetByCustomerIdAsync(customerId, ct);
        return Result<IEnumerable<BookDto>>.Success(books.Select(b => MapToDto(b, b.Customer?.FullName ?? "")));
    }

    public async Task<Result> DeleteAsync(int id, CancellationToken ct = default)
    {
        var book = await _bookRepository.GetByIdAsync(id, ct);
        if (book == null)
        {
            return Result.Failure("Book không tìm thấy", "NOT_FOUND");
        }

        await _bookRepository.DeleteAsync(id, ct);
        return Result.Success();
    }

    public async Task<Result> SetActiveAsync(int id, bool isActive, CancellationToken ct = default)
    {
        var book = await _bookRepository.GetByIdAsync(id, ct);
        if (book == null)
        {
            return Result.Failure("Book không tìm thấy", "NOT_FOUND");
        }

        book.IsActive = isActive;
        await _bookRepository.UpdateAsync(book, ct);

        return Result.Success();
    }

    private static BookDto MapToDto(BookEntity book, string customerName)
    {
        return new BookDto
        {
            Id = book.Id,
            CustomerId = book.CustomerId,
            CustomerName = customerName,
            Name = book.Name,
            Description = book.Description,
            Icon = book.Icon,
            Color = book.Color,
            BookType = book.BookType,
            IsDefault = book.IsDefault,
            IsActive = book.IsActive,
            TotalSpent = book.TotalSpent,
            TotalIncome = book.TotalIncome,
            CreationTime = book.CreationTime
        };
    }
}