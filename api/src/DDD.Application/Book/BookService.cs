using DDD.Application.Common;
using DDD.Application.Contracts.Book;
using DDD.Domain.Interfaces.Repositories;

namespace DDD.Application.Book;

public class BookService : IBookService
{
    private readonly IBookRepository _bookRepository;
    private readonly IBookTransactionRepository _transactionRepository;
    private readonly ResourceGuard _guard;

    public BookService(
        IBookRepository bookRepository,
        IBookTransactionRepository transactionRepository,
        ResourceGuard guard)
    {
        _bookRepository = bookRepository;
        _transactionRepository = transactionRepository;
        _guard = guard;
    }

    public async Task<List<BookDto>> GetByCustomerIdAsync(Guid customerId)
    {
        _guard.EnsureCustomer(customerId);

        var books = await _bookRepository.GetByCustomerIdAsync(customerId);
        return books.Select(MapBookToDto).ToList();
    }

    public async Task<BookDto?> GetByIdAsync(Guid id)
    {
        var book = await _bookRepository.GetByIdAsync(id);
        if (book == null) return null;

        _guard.EnsureCustomer(book.CustomerId);
        return MapBookToDto(book);
    }

    public async Task<(IEnumerable<BookDto> items, int total)> GetAllAsync(int page = 1, int pageSize = 10, string? search = null)
    {
        _guard.EnsureAdmin();

        var (books, total) = await _bookRepository.GetAllAsync(page, pageSize, search);
        return (books.Select(MapBookToDto), total);
    }

    public async Task<BookDto> CreateAsync(Guid customerId, CreateBookRequest request)
    {
        _guard.EnsureCustomer(customerId);

        var book = new Domain.Entities.Book
        {
            CustomerId = customerId,
            Name = request.Name,
            Description = request.Description,
            Color = request.Color,
            Icon = request.Icon,
            IsDefault = request.IsDefault,
            IsActive = true
        };

        await _bookRepository.AddAsync(book);
        return MapBookToDto(book);
    }

    public async Task<BookDto> UpdateAsync(Guid id, UpdateBookRequest request)
    {
        var book = await _bookRepository.GetByIdAsync(id);
        if (book == null) throw new InvalidOperationException("Book not found");

        _guard.EnsureCustomer(book.CustomerId);

        if (request.Name != null) book.Name = request.Name;
        if (request.Description != null) book.Description = request.Description;
        if (request.Color != null) book.Color = request.Color;
        if (request.Icon != null) book.Icon = request.Icon;
        if (request.IsDefault.HasValue) book.IsDefault = request.IsDefault.Value;
        if (request.IsActive.HasValue) book.IsActive = request.IsActive.Value;

        await _bookRepository.UpdateAsync(book);
        return MapBookToDto(book);
    }

    public async Task DeleteAsync(Guid id)
    {
        await _guard.EnsureBookAsync(id);
        await _bookRepository.DeleteAsync(id);
    }

    public async Task<List<BookTransactionDto>> GetTransactionsByBookIdAsync(Guid bookId)
    {
        await _guard.EnsureBookAsync(bookId);

        var transactions = await _transactionRepository.GetByBookIdAsync(bookId);
        return transactions.Select(MapTransactionToDto).ToList();
    }

    public async Task<List<BookTransactionDto>> GetTransactionsByDateRangeAsync(Guid bookId, DateTime startDate, DateTime endDate)
    {
        await _guard.EnsureBookAsync(bookId);

        var transactions = await _transactionRepository.GetByDateRangeAsync(bookId, startDate, endDate);
        return transactions.Select(MapTransactionToDto).ToList();
    }

    public async Task<BookTransactionDto> CreateTransactionAsync(CreateBookTransactionRequest request)
    {
        await _guard.EnsureBookAsync(request.BookId);

        var transaction = new Domain.Entities.BookTransaction
        {
            BookId = request.BookId,
            WalletId = request.WalletId,
            CategoryId = request.CategoryId,
            Description = request.Description,
            Amount = request.Amount,
            TransactionType = request.TransactionType,
            TransactionDate = request.TransactionDate,
            Note = request.Note,
            Color = request.Color,
            IsRecurring = request.IsRecurring,
            RecurringRuleId = request.RecurringRuleId
        };

        await _transactionRepository.AddAsync(transaction);
        return MapTransactionToDto(transaction);
    }

    public async Task<BookTransactionDto> UpdateTransactionAsync(Guid id, UpdateBookTransactionRequest request)
    {
        var transaction = await _transactionRepository.GetByIdAsync(id);
        if (transaction == null) throw new InvalidOperationException("Transaction not found");

        await _guard.EnsureBookAsync(transaction.BookId);

        if (request.WalletId.HasValue) transaction.WalletId = request.WalletId.Value;
        if (request.CategoryId.HasValue) transaction.CategoryId = request.CategoryId.Value;
        if (request.Description != null) transaction.Description = request.Description;
        if (request.Amount.HasValue) transaction.Amount = request.Amount.Value;
        if (request.TransactionType.HasValue) transaction.TransactionType = request.TransactionType.Value;
        if (request.TransactionDate.HasValue) transaction.TransactionDate = request.TransactionDate.Value;
        if (request.Note != null) transaction.Note = request.Note;
        if (request.Color != null) transaction.Color = request.Color;

        await _transactionRepository.UpdateAsync(transaction);
        return MapTransactionToDto(transaction);
    }

    public async Task DeleteTransactionAsync(Guid id)
    {
        var transaction = await _transactionRepository.GetByIdAsync(id)
            ?? throw new InvalidOperationException("Transaction not found");

        await _guard.EnsureBookAsync(transaction.BookId);
        await _transactionRepository.DeleteAsync(id);
    }

    private static BookDto MapBookToDto(Domain.Entities.Book book)
    {
        return new BookDto
        {
            Id = book.Id,
            CustomerId = book.CustomerId,
            Name = book.Name,
            Description = book.Description,
            Color = book.Color,
            Icon = book.Icon,
            IsDefault = book.IsDefault,
            IsActive = book.IsActive,
            CreatedAt = book.CreatedAt
        };
    }

    private static BookTransactionDto MapTransactionToDto(Domain.Entities.BookTransaction transaction)
    {
        return new BookTransactionDto
        {
            Id = transaction.Id,
            BookId = transaction.BookId,
            WalletId = transaction.WalletId,
            CategoryId = transaction.CategoryId,
            CategoryName = transaction.Category?.Name ?? "",
            Description = transaction.Description,
            Amount = transaction.Amount,
            TransactionType = transaction.TransactionType,
            TransactionDate = transaction.TransactionDate,
            Note = transaction.Note,
            Color = transaction.Color,
            IsRecurring = transaction.IsRecurring,
            RecurringRuleId = transaction.RecurringRuleId
        };
    }
}