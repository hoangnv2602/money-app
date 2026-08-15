using DDD.Domain.Entities;

namespace DDD.Domain.Interfaces.Repositories;

public interface IWalletRepository
{
    Task<Wallet?> GetByIdAsync(Guid id);
    Task<IEnumerable<Wallet>> GetByCustomerIdAsync(Guid customerId);
    Task<Wallet?> GetDefaultAsync(Guid customerId);
    Task<Wallet> AddAsync(Wallet wallet);
    Task UpdateAsync(Wallet wallet);
    Task DeleteAsync(Guid id);
}