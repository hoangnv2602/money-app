using BookEntity = Api.Src.Domain.Entities.Book;

namespace Api.Src.Domain.Interfaces.Repositories;

public interface IBookRepository
{
    Task<BookEntity?> GetByIdAsync(int id, CancellationToken ct = default);
    Task<IEnumerable<BookEntity>> GetByCustomerIdAsync(int customerId, CancellationToken ct = default);
    Task<(IEnumerable<BookEntity> Books, int Total)> GetAllAsync(int page, int pageSize, string? search, CancellationToken ct = default);
    Task<BookEntity> AddAsync(BookEntity book, CancellationToken ct = default);
    Task UpdateAsync(BookEntity book, CancellationToken ct = default);
    Task DeleteAsync(int id, CancellationToken ct = default);
}