using BookTransactionEntity = Api.Src.Domain.Entities.BookTransaction;

namespace Api.Src.Domain.Interfaces.Repositories;

public interface IBookTransactionRepository
{
    Task<BookTransactionEntity?> GetByIdAsync(int id, CancellationToken ct = default);
    Task<IEnumerable<BookTransactionEntity>> GetByBookIdAsync(int bookId, CancellationToken ct = default);
    Task<(IEnumerable<BookTransactionEntity> Transactions, int Total)> GetAllAsync(
        int page, int pageSize, int? bookId, int? customerId, DateTime? fromDate, DateTime? toDate, string? search, CancellationToken ct = default);
    Task<BookTransactionEntity> AddAsync(BookTransactionEntity transaction, CancellationToken ct = default);
    Task UpdateAsync(BookTransactionEntity transaction, CancellationToken ct = default);
    Task DeleteAsync(int id, CancellationToken ct = default);
}