using DDD.Application.Common;
using DDD.Application.Contracts.Wallet;
using DDD.Domain.Interfaces.Repositories;

namespace DDD.Application.Wallet;

public class WalletService : IWalletService
{
    private readonly IWalletRepository _walletRepository;
    private readonly IBookTransactionRepository _transactionRepository;
    private readonly ResourceGuard _guard;

    public WalletService(
        IWalletRepository walletRepository,
        IBookTransactionRepository transactionRepository,
        ResourceGuard guard)
    {
        _walletRepository = walletRepository;
        _transactionRepository = transactionRepository;
        _guard = guard;
    }

    public async Task<List<WalletDto>> GetByCustomerIdAsync(Guid customerId)
    {
        _guard.EnsureCustomer(customerId);

        var wallets = await _walletRepository.GetByCustomerIdAsync(customerId);
        var result = new List<WalletDto>();
        
        foreach (var wallet in wallets)
        {
            // Calculate balance from BookTransactions
            wallet.Balance = await _transactionRepository.GetBalanceByWalletIdAsync(wallet.Id);
            result.Add(MapWalletToDto(wallet));
        }
        
        return result;
    }

    public async Task<WalletDto?> GetByIdAsync(Guid id)
    {
        var wallet = await _walletRepository.GetByIdAsync(id);
        if (wallet == null) return null;

        _guard.EnsureCustomer(wallet.CustomerId);
        
        // Calculate balance from BookTransactions
        wallet.Balance = await _transactionRepository.GetBalanceByWalletIdAsync(id);
        return MapWalletToDto(wallet);
    }

    public async Task<WalletDto> CreateAsync(Guid customerId, CreateWalletRequest request)
    {
        _guard.EnsureCustomer(customerId);

        var wallet = new Domain.Entities.Wallet
        {
            CustomerId = customerId,
            Name = request.Name,
            Currency = request.Currency ?? "VND",
            Color = request.Color ?? "#2563EB",
            WalletType = request.WalletType,
            BankName = request.BankName,
            GoalAmount = request.GoalAmount,
            EndDate = request.EndDate,
            IsDefault = request.IsDefault,
            ExcludeFromTotal = request.ExcludeFromTotal,
            IsActive = true,
            Balance = request.InitialBalance
        };

        await _walletRepository.AddAsync(wallet);
        return MapWalletToDto(wallet);
    }

    public async Task<WalletDto> UpdateAsync(Guid id, UpdateWalletRequest request)
    {
        var wallet = await _walletRepository.GetByIdAsync(id)
            ?? throw new InvalidOperationException("Wallet not found");

        _guard.EnsureCustomer(wallet.CustomerId);

        if (request.Name != null)
            wallet.Name = request.Name;
        if (request.Color != null)
            wallet.Color = request.Color;
        if (request.IsDefault.HasValue)
            wallet.IsDefault = request.IsDefault.Value;
        if (request.IsActive.HasValue)
            wallet.IsActive = request.IsActive.Value;

        await _walletRepository.UpdateAsync(wallet);
        return MapWalletToDto(wallet);
    }

    public async Task DeleteAsync(Guid id)
    {
        await _guard.EnsureWalletAsync(id);
        await _walletRepository.DeleteAsync(id);
    }

    private static WalletDto MapWalletToDto(Domain.Entities.Wallet wallet)
    {
        return new WalletDto
        {
            Id = wallet.Id,
            CustomerId = wallet.CustomerId,
            Name = wallet.Name,
            Balance = wallet.Balance,
            Currency = wallet.Currency,
            Color = wallet.Color,
            WalletType = wallet.WalletType,
            BankName = wallet.BankName,
            GoalAmount = wallet.GoalAmount,
            EndDate = wallet.EndDate,
            IsDefault = wallet.IsDefault,
            IsActive = wallet.IsActive,
            ExcludeFromTotal = wallet.ExcludeFromTotal
        };
    }
}