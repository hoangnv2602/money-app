using DDD.Domain.Entities;

namespace DDD.Domain.Interfaces.Repositories;

public interface IBookRepository
{
    Task<Book?> GetByIdAsync(Guid id);
    Task<IEnumerable<Book>> GetByCustomerIdAsync(Guid customerId);
    Task<Book?> GetDefaultAsync(Guid customerId);
    Task<(IEnumerable<Book> items, int total)> GetAllAsync(int page = 1, int pageSize = 10, string? search = null);
    Task<Book> AddAsync(Book book);
    Task UpdateAsync(Book book);
    Task DeleteAsync(Guid id);
}