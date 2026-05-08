using TransactionEntity = Api.Src.Domain.Entities.Transaction;

namespace Api.Src.Domain.Interfaces.Repositories;

public interface ITransactionRepository
{
    Task<TransactionEntity?> GetByIdAsync(int id, CancellationToken ct = default);
    Task<IEnumerable<TransactionEntity>> GetByBookIdAsync(int bookId, CancellationToken ct = default);
    Task<(IEnumerable<TransactionEntity> Transactions, int Total)> GetAllAsync(int page, int pageSize, int? bookId, int? customerId, DateTime? fromDate, DateTime? toDate, string? search, CancellationToken ct = default);
    Task<TransactionEntity> AddAsync(TransactionEntity transaction, CancellationToken ct = default);
    Task UpdateAsync(TransactionEntity transaction, CancellationToken ct = default);
    Task DeleteAsync(int id, CancellationToken ct = default);
    Task<decimal> GetTotalByBookIdAsync(int bookId, CancellationToken ct = default);
}