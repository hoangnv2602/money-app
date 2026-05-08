using Api.Src.Application.BookTransaction.DTOs;
using Api.Src.Domain.Interfaces.Repositories;
using Api.Shared.Application.Common;
using BookTransactionEntity = Api.Src.Domain.Entities.BookTransaction;
using BookEntity = Api.Src.Domain.Entities.Book;
using CategoryEntity = Api.Src.Domain.Entities.Category;

namespace Api.Src.Application.BookTransaction.Services;

public interface IBookTransactionService
{
    Task<Result<BookTransactionDto>> CreateAsync(CreateBookTransactionRequest request, CancellationToken ct = default);
    Task<Result<BookTransactionDto>> UpdateAsync(int id, UpdateBookTransactionRequest request, CancellationToken ct = default);
    Task<Result<BookTransactionPagedResult>> GetAllAsync(int page, int pageSize, int? bookId, int? customerId, DateTime? fromDate, DateTime? toDate, string? search, CancellationToken ct = default);
    Task<Result<BookTransactionDto>> GetByIdAsync(int id, CancellationToken ct = default);
    Task<Result<IEnumerable<BookTransactionDto>>> GetByBookIdAsync(int bookId, CancellationToken ct = default);
    Task<Result> DeleteAsync(int id, CancellationToken ct = default);
}

public class BookTransactionService : IBookTransactionService
{
    private readonly IBookTransactionRepository _transactionRepository;
    private readonly IBookRepository _bookRepository;
    private readonly ICategoryRepository _categoryRepository;

    public BookTransactionService(
        IBookTransactionRepository transactionRepository,
        IBookRepository bookRepository,
        ICategoryRepository categoryRepository)
    {
        _transactionRepository = transactionRepository;
        _bookRepository = bookRepository;
        _categoryRepository = categoryRepository;
    }

    public async Task<Result<BookTransactionDto>> CreateAsync(CreateBookTransactionRequest request, CancellationToken ct = default)
    {
        // Validate book exists
        var book = await _bookRepository.GetByIdAsync(request.BookId, ct);
        if (book == null)
        {
            return Result<BookTransactionDto>.Failure("Book không tìm thấy", "BOOK_NOT_FOUND");
        }

        // Validate category exists
        var category = await _categoryRepository.GetByIdAsync(request.CategoryId, ct);
        if (category == null)
        {
            return Result<BookTransactionDto>.Failure("Category không tìm thấy", "CATEGORY_NOT_FOUND");
        }

        var transaction = new BookTransactionEntity
        {
            BookId = request.BookId,
            CategoryId = request.CategoryId,
            TransactionType = request.TransactionType.ToUpper(),
            Amount = request.Amount,
            Description = request.Description,
            Note = request.Note,
            TransactionDate = request.TransactionDate,
            HasReceipt = request.HasReceipt,
            ReceiptUrl = request.ReceiptUrl,
            Status = request.Status.ToUpper(),
            IsActive = true,
            CreationTime = DateTime.UtcNow
        };

        await _transactionRepository.AddAsync(transaction, ct);

        // Update book totals
        if (request.TransactionType.ToUpper() == "EXPENSE")
            book.TotalSpent += request.Amount;
        else
            book.TotalIncome += request.Amount;
        await _bookRepository.UpdateAsync(book, ct);

        return Result<BookTransactionDto>.Success(MapToDto(transaction, book, category));
    }

    public async Task<Result<BookTransactionDto>> UpdateAsync(int id, UpdateBookTransactionRequest request, CancellationToken ct = default)
    {
        var transaction = await _transactionRepository.GetByIdAsync(id, ct);
        if (transaction == null)
        {
            return Result<BookTransactionDto>.Failure("Transaction không tìm thấy", "NOT_FOUND");
        }

        if (request.CategoryId.HasValue)
            transaction.CategoryId = request.CategoryId.Value;
        if (!string.IsNullOrEmpty(request.TransactionType))
            transaction.TransactionType = request.TransactionType.ToUpper();
        if (request.Amount.HasValue)
            transaction.Amount = request.Amount.Value;
        if (request.Description != null)
            transaction.Description = request.Description;
        if (request.Note != null)
            transaction.Note = request.Note;
        if (request.TransactionDate.HasValue)
            transaction.TransactionDate = request.TransactionDate.Value;
        if (request.HasReceipt.HasValue)
            transaction.HasReceipt = request.HasReceipt.Value;
        if (request.ReceiptUrl != null)
            transaction.ReceiptUrl = request.ReceiptUrl;
        if (!string.IsNullOrEmpty(request.Status))
            transaction.Status = request.Status.ToUpper();
        if (request.IsActive.HasValue)
            transaction.IsActive = request.IsActive.Value;

        await _transactionRepository.UpdateAsync(transaction, ct);

        var category = await _categoryRepository.GetByIdAsync(transaction.CategoryId, ct);
        return Result<BookTransactionDto>.Success(MapToDto(transaction, transaction.Book, category!));
    }

    public async Task<Result<BookTransactionPagedResult>> GetAllAsync(
        int page, int pageSize, int? bookId, int? customerId, DateTime? fromDate, DateTime? toDate, string? search, CancellationToken ct = default)
    {
        var (transactions, total) = await _transactionRepository.GetAllAsync(page, pageSize, bookId, customerId, fromDate, toDate, search, ct);

        return Result<BookTransactionPagedResult>.Success(new BookTransactionPagedResult
        {
            Transactions = transactions.Select(t => MapToDto(t, t.Book, t.Category)),
            Total = total,
            Page = page,
            PageSize = pageSize
        });
    }

    public async Task<Result<BookTransactionDto>> GetByIdAsync(int id, CancellationToken ct = default)
    {
        var transaction = await _transactionRepository.GetByIdAsync(id, ct);
        if (transaction == null)
        {
            return Result<BookTransactionDto>.Failure("Transaction không tìm thấy", "NOT_FOUND");
        }

        return Result<BookTransactionDto>.Success(MapToDto(transaction, transaction.Book, transaction.Category));
    }

    public async Task<Result<IEnumerable<BookTransactionDto>>> GetByBookIdAsync(int bookId, CancellationToken ct = default)
    {
        var transactions = await _transactionRepository.GetByBookIdAsync(bookId, ct);
        var book = await _bookRepository.GetByIdAsync(bookId, ct);
        
        return Result<IEnumerable<BookTransactionDto>>.Success(
            transactions.Select(t => MapToDto(t, book!, t.Category))
        );
    }

    public async Task<Result> DeleteAsync(int id, CancellationToken ct = default)
    {
        var transaction = await _transactionRepository.GetByIdAsync(id, ct);
        if (transaction == null)
        {
            return Result.Failure("Transaction không tìm thấy", "NOT_FOUND");
        }

        await _transactionRepository.DeleteAsync(id, ct);
        return Result.Success();
    }

    private static BookTransactionDto MapToDto(BookTransactionEntity transaction, BookEntity book, CategoryEntity category)
    {
        return new BookTransactionDto
        {
            Id = transaction.Id,
            BookId = transaction.BookId,
            BookName = book.Name,
            CustomerId = book.CustomerId,
            CustomerName = book.Customer?.FullName ?? "",
            CategoryId = transaction.CategoryId,
            CategoryName = category.Name,
            CategoryIcon = category.IconName ?? "",
            TransactionType = transaction.TransactionType,
            Amount = transaction.Amount,
            Description = transaction.Description,
            Note = transaction.Note,
            TransactionDate = transaction.TransactionDate,
            HasReceipt = transaction.HasReceipt,
            ReceiptUrl = transaction.ReceiptUrl,
            Status = transaction.Status,
            IsActive = transaction.IsActive,
            CreationTime = transaction.CreationTime
        };
    }
}