using DDD.Application.Contracts.Wallet;

namespace DDD.Application.Wallet;

public interface IWalletService
{
    Task<List<WalletDto>> GetByCustomerIdAsync(Guid customerId);
    Task<WalletDto?> GetByIdAsync(Guid id);
    Task<WalletDto> CreateAsync(Guid customerId, CreateWalletRequest request);
    Task<WalletDto> UpdateAsync(Guid id, UpdateWalletRequest request);
    Task DeleteAsync(Guid id);
}
