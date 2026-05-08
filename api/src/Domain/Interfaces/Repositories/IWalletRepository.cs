using Api.Src.Domain.Interfaces.Repositories;
using Api.Src.Domain.Entities;

namespace Api.Src.Domain.Interfaces.Repositories;

public interface IWalletRepository
{
    Task<Wallet?> GetByIdAsync(int id, CancellationToken ct = default);
    Task<Wallet?> GetByCustomerIdAsync(int customerId, CancellationToken ct = default);
    Task<IEnumerable<Wallet>> GetAllByCustomerIdAsync(int customerId, CancellationToken ct = default);
    Task<Wallet> AddAsync(Wallet wallet, CancellationToken ct = default);
    Task UpdateAsync(Wallet wallet, CancellationToken ct = default);
    Task DeleteAsync(int id, CancellationToken ct = default);
}