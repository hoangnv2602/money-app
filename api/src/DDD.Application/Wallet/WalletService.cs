using DDD.Application.Common;
using DDD.Application.Contracts.Wallet;
using DDD.Domain.Entities;
using DDD.Domain.Interfaces.Repositories;

namespace DDD.Application.Wallet;

public class WalletService : IWalletService
{
    private readonly IWalletRepository _walletRepository;
    private readonly ITransactionRepository _transactionRepository;
    private readonly ResourceGuard _guard;

    public WalletService(
        IWalletRepository walletRepository,
        ITransactionRepository transactionRepository,
        ResourceGuard guard)
    {
        _walletRepository = walletRepository;
        _transactionRepository = transactionRepository;
        _guard = guard;
    }

    public async Task<List<WalletDto>> GetByCustomerIdAsync(Guid customerId)
    {
        _guard.EnsureCustomer(customerId);

        var wallets = (await _walletRepository.GetByCustomerIdAsync(customerId)).ToList();

        // Một truy vấn gộp cho mọi ví thay vì mỗi ví một lần đọc.
        var netAmounts = await _transactionRepository.GetNetAmountByWalletIdsAsync(wallets.Select(w => w.Id));

        return wallets
            .Select(w => MapWalletToDto(w, netAmounts.GetValueOrDefault(w.Id)))
            .ToList();
    }

    public async Task<WalletSummaryDto> GetSummaryAsync(Guid customerId)
    {
        _guard.EnsureCustomer(customerId);

        var wallets = (await _walletRepository.GetByCustomerIdAsync(customerId))
            .Where(w => w.IsActive)
            .ToList();

        var netAmounts = await _transactionRepository.GetNetAmountByWalletIdsAsync(wallets.Select(w => w.Id));

        var counted = wallets.Where(w => !w.ExcludeFromTotal).ToList();

        return new WalletSummaryDto
        {
            // Gom theo loại tiền thay vì cộng dồn tất cả: 1 triệu VND và 40 USD không
            // cộng được với nhau nếu không có tỷ giá.
            Totals = counted
                .GroupBy(w => w.Currency)
                .Select(g => new CurrencyTotalDto
                {
                    Currency = g.Key,
                    Total = g.Sum(w => w.InitialBalance + netAmounts.GetValueOrDefault(w.Id)),
                    WalletCount = g.Count()
                })
                .OrderByDescending(t => t.WalletCount)
                .ThenBy(t => t.Currency)
                .ToList(),
            ExcludedWalletCount = wallets.Count - counted.Count
        };
    }

    public async Task<WalletDto?> GetByIdAsync(Guid id)
    {
        var wallet = await _walletRepository.GetByIdAsync(id);
        if (wallet == null) return null;

        _guard.EnsureCustomer(wallet.CustomerId);

        var net = await _transactionRepository.GetNetAmountByWalletIdAsync(id);
        return MapWalletToDto(wallet, net);
    }

    public async Task<WalletDto> CreateAsync(Guid customerId, CreateWalletRequest request)
    {
        _guard.EnsureCustomer(customerId);

        if (!Enum.IsDefined(typeof(WalletType), request.WalletType))
            throw new ArgumentException($"Loại ví không hợp lệ: {request.WalletType}.");

        // Gửi lại thao tác đã thành công thì trả lại bản ghi cũ, không tạo ví thứ hai.
        if (request.Id.HasValue)
        {
            var existing = await _walletRepository.GetByIdAsync(request.Id.Value);
            if (existing != null)
            {
                _guard.EnsureCustomer(existing.CustomerId);

                var net = await _transactionRepository.GetNetAmountByWalletIdAsync(existing.Id);
                return MapWalletToDto(existing, net);
            }
        }

        var wallet = new Domain.Entities.Wallet
        {
            Id = request.Id ?? Guid.NewGuid(),
            CustomerId = customerId,
            Name = request.Name,
            Currency = request.Currency ?? "VND",
            Color = request.Color ?? "#2563EB",
            WalletType = (WalletType)request.WalletType,
            BankName = request.BankName,
            InitialBalance = request.InitialBalance,
            IsDefault = request.IsDefault,
            ExcludeFromTotal = request.ExcludeFromTotal,
            IsActive = true
        };

        await _walletRepository.AddAsync(wallet);

        // Ví mới chưa có giao dịch nên số dư đúng bằng số dư ban đầu.
        return MapWalletToDto(wallet, 0m);
    }

    public async Task<WalletDto> UpdateAsync(Guid id, UpdateWalletRequest request)
    {
        var wallet = await _walletRepository.GetByIdAsync(id)
            ?? throw new KeyNotFoundException("Wallet not found");

        _guard.EnsureCustomer(wallet.CustomerId);

        if (request.Name != null) wallet.Name = request.Name;
        if (request.Color != null) wallet.Color = request.Color;
        if (request.BankName != null) wallet.BankName = request.BankName;
        if (request.InitialBalance.HasValue) wallet.InitialBalance = request.InitialBalance.Value;
        if (request.IsDefault.HasValue) wallet.IsDefault = request.IsDefault.Value;
        if (request.IsActive.HasValue) wallet.IsActive = request.IsActive.Value;
        if (request.ExcludeFromTotal.HasValue) wallet.ExcludeFromTotal = request.ExcludeFromTotal.Value;

        wallet.UpdatedAt = DateTime.UtcNow;
        await _walletRepository.UpdateAsync(wallet);

        var net = await _transactionRepository.GetNetAmountByWalletIdAsync(id);
        return MapWalletToDto(wallet, net);
    }

    public async Task DeleteAsync(Guid id)
    {
        await _guard.EnsureWalletAsync(id);
        await _walletRepository.DeleteAsync(id);
    }

    private static WalletDto MapWalletToDto(Domain.Entities.Wallet wallet, decimal netAmount)
    {
        return new WalletDto
        {
            Id = wallet.Id,
            CustomerId = wallet.CustomerId,
            Name = wallet.Name,
            InitialBalance = wallet.InitialBalance,
            Balance = wallet.InitialBalance + netAmount,
            Currency = wallet.Currency,
            Color = wallet.Color,
            WalletType = (int)wallet.WalletType,
            BankName = wallet.BankName,
            IsDefault = wallet.IsDefault,
            IsActive = wallet.IsActive,
            ExcludeFromTotal = wallet.ExcludeFromTotal,
            CreatedAt = wallet.CreatedAt
        };
    }
}
