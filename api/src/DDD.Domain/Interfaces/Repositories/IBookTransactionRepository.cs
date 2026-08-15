using DDD.Domain.Entities;

namespace DDD.Domain.Interfaces.Repositories;

public interface IBookTransactionRepository
{
    Task<BookTransaction?> GetByIdAsync(Guid id);
    Task<IEnumerable<BookTransaction>> GetByBookIdAsync(Guid bookId);
    Task<IEnumerable<BookTransaction>> GetByWalletIdAsync(Guid walletId);
    Task<decimal> GetBalanceByWalletIdAsync(Guid walletId);
    Task<IEnumerable<BookTransaction>> GetByDateRangeAsync(Guid bookId, DateTime startDate, DateTime endDate);
    Task<BookTransaction> AddAsync(BookTransaction transaction);
    Task UpdateAsync(BookTransaction transaction);
    Task DeleteAsync(Guid id);
}