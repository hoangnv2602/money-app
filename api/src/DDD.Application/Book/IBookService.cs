using DDD.Application.Contracts.Book;

namespace DDD.Application.Book;

public interface IBookService
{
    Task<List<BookDto>> GetByCustomerIdAsync(Guid customerId);
    Task<BookDto?> GetByIdAsync(Guid id);
    Task<(IEnumerable<BookDto> items, int total)> GetAllAsync(int page = 1, int pageSize = 10, string? search = null);
    Task<BookDto> CreateAsync(Guid customerId, CreateBookRequest request);
    Task<BookDto> UpdateAsync(Guid id, UpdateBookRequest request);
    Task DeleteAsync(Guid id);
    Task<List<BookTransactionDto>> GetTransactionsByBookIdAsync(Guid bookId);
    Task<List<BookTransactionDto>> GetTransactionsByDateRangeAsync(Guid bookId, DateTime startDate, DateTime endDate);
    Task<BookTransactionDto> CreateTransactionAsync(CreateBookTransactionRequest request);
    Task<BookTransactionDto> UpdateTransactionAsync(Guid id, UpdateBookTransactionRequest request);
    Task DeleteTransactionAsync(Guid id);
}
