using DDD.Application.Contracts.Transaction;

namespace DDD.Application.Transaction;

public interface ITransactionService
{
    Task<List<TransactionDto>> GetByBookIdAsync(Guid bookId);
    Task<List<TransactionDto>> GetByWalletIdAsync(Guid walletId);
    Task<List<TransactionDto>> GetByDateRangeAsync(Guid bookId, DateTime startDate, DateTime endDate);
    Task<TransactionDto?> GetByIdAsync(Guid id);
    Task<TransactionDto> CreateAsync(CreateTransactionRequest request);
    Task<TransactionDto> UpdateAsync(Guid id, UpdateTransactionRequest request);
    Task DeleteAsync(Guid id);
}
