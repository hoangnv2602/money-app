using DDD.Application.Common;
using DDD.Application.Contracts.Budget;
using DDD.Domain.Interfaces.Repositories;
using BudgetEntity = DDD.Domain.Entities.Budget;

namespace DDD.Application.Budget;

/// <summary>
/// Ngân sách thuộc về người dùng, không thuộc ví. Số đã tiêu luôn tính từ giao dịch
/// nên không bao giờ lệch với thực tế.
/// </summary>
public class BudgetService : IBudgetService
{
    private const string FallbackCurrency = "VND";

    private readonly IBudgetRepository _budgetRepository;
    private readonly ITransactionRepository _transactionRepository;
    private readonly IWalletRepository _walletRepository;
    private readonly ResourceGuard _guard;

    public BudgetService(
        IBudgetRepository budgetRepository,
        ITransactionRepository transactionRepository,
        IWalletRepository walletRepository,
        ResourceGuard guard)
    {
        _budgetRepository = budgetRepository;
        _transactionRepository = transactionRepository;
        _walletRepository = walletRepository;
        _guard = guard;
    }

    public async Task<List<BudgetDto>> GetMineAsync()
    {
        var customerId = _guard.RequireCustomerId();
        var budgets = (await _budgetRepository.GetByCustomerIdAsync(customerId)).ToList();
        return await MapWithSpentAsync(budgets);
    }

    public async Task<List<BudgetDto>> GetByMonthYearAsync(int month, int year, Guid? walletId = null)
    {
        var customerId = _guard.RequireCustomerId();
        EnsureMonthYear(month, year);

        if (walletId.HasValue)
            await _guard.EnsureWalletAsync(walletId.Value);

        var budgets = (await _budgetRepository.GetByMonthYearAsync(customerId, month, year, walletId)).ToList();
        return await MapWithSpentAsync(budgets);
    }

    public async Task<BudgetDto?> GetByIdAsync(Guid id)
    {
        var budget = await _budgetRepository.GetByIdAsync(id);
        if (budget == null) return null;

        _guard.EnsureCustomer(budget.CustomerId);

        var spent = await _transactionRepository.GetSpentAmountAsync(
            budget.CustomerId, budget.WalletId, budget.CategoryId,
            budget.Month, budget.Year, budget.Currency);

        return MapBudgetToDto(budget, spent);
    }

    public async Task<BudgetDto> CreateAsync(CreateBudgetRequest request)
    {
        var customerId = _guard.RequireCustomerId();
        EnsureMonthYear(request.Month, request.Year);

        if (request.Amount <= 0)
            throw new ArgumentException("Hạn mức ngân sách phải lớn hơn 0.");

        if (request.WalletId.HasValue)
            await _guard.EnsureWalletAsync(request.WalletId.Value);

        // Gửi lại thao tác đã thành công thì trả lại bản ghi cũ. Phải kiểm trước bước
        // báo trùng bên dưới: lần gửi lại nào cũng "trùng" với chính nó, mà báo lỗi
        // trùng thì hàng đợi ngoại tuyến kẹt lại vĩnh viễn ở thao tác đó.
        if (request.Id.HasValue)
        {
            var existing = await _budgetRepository.GetByIdAsync(request.Id.Value);
            if (existing != null)
            {
                _guard.EnsureCustomer(existing.CustomerId);
                return MapBudgetToDto(existing, await _transactionRepository.GetSpentAmountAsync(
                    existing.CustomerId, existing.WalletId, existing.CategoryId,
                    existing.Month, existing.Year, existing.Currency));
            }
        }

        var currency = await ResolveCurrencyAsync(customerId, request.WalletId, request.Currency);

        // Báo lỗi rõ ràng thay vì để unique index ném ra lỗi DB khó hiểu.
        var duplicate = await _budgetRepository.FindDuplicateAsync(
            customerId, request.CategoryId, request.WalletId, currency, request.Month, request.Year);

        if (duplicate != null)
            throw new InvalidOperationException(
                $"Đã có ngân sách {currency} cho danh mục này trong tháng {request.Month}/{request.Year}.");

        var budget = new BudgetEntity
        {
            Id = request.Id ?? Guid.NewGuid(),
            CustomerId = customerId,
            WalletId = request.WalletId,
            Name = request.Name,
            Currency = currency,
            Amount = request.Amount,
            Month = request.Month,
            Year = request.Year,
            CategoryId = request.CategoryId,
            IsActive = true
        };

        await _budgetRepository.AddAsync(budget);

        var spent = await _transactionRepository.GetSpentAmountAsync(
            customerId, budget.WalletId, budget.CategoryId, budget.Month, budget.Year, currency);

        return MapBudgetToDto(budget, spent);
    }

    public async Task<BudgetDto> UpdateAsync(Guid id, UpdateBudgetRequest request)
    {
        var budget = await _budgetRepository.GetByIdAsync(id)
            ?? throw new KeyNotFoundException("Budget not found");

        _guard.EnsureCustomer(budget.CustomerId);

        if (request.Name != null) budget.Name = request.Name;
        if (request.Amount.HasValue)
        {
            if (request.Amount.Value <= 0)
                throw new ArgumentException("Hạn mức ngân sách phải lớn hơn 0.");

            budget.Amount = request.Amount.Value;
        }
        if (request.IsActive.HasValue) budget.IsActive = request.IsActive.Value;

        budget.UpdatedAt = DateTime.UtcNow;
        await _budgetRepository.UpdateAsync(budget);

        var spent = await _transactionRepository.GetSpentAmountAsync(
            budget.CustomerId, budget.WalletId, budget.CategoryId,
            budget.Month, budget.Year, budget.Currency);

        return MapBudgetToDto(budget, spent);
    }

    public async Task DeleteAsync(Guid id)
    {
        var budget = await _budgetRepository.GetByIdAsync(id)
            ?? throw new KeyNotFoundException("Budget not found");

        _guard.EnsureCustomer(budget.CustomerId);
        await _budgetRepository.DeleteAsync(id);
    }

    private async Task<List<BudgetDto>> MapWithSpentAsync(List<BudgetEntity> budgets)
    {
        if (budgets.Count == 0) return [];

        var spent = await _transactionRepository.GetSpentAmountsAsync(budgets);
        return budgets.Select(b => MapBudgetToDto(b, spent.GetValueOrDefault(b.Id))).ToList();
    }

    /// <summary>
    /// Loại tiền của ngân sách: ưu tiên giá trị client gửi, rồi tới tiền của ví được bó,
    /// rồi tới ví mặc định của người dùng. Không suy ra được thì dùng VND.
    /// </summary>
    private async Task<string> ResolveCurrencyAsync(Guid customerId, Guid? walletId, string? requested)
    {
        if (!string.IsNullOrWhiteSpace(requested))
            return requested.Trim().ToUpperInvariant();

        if (walletId.HasValue)
        {
            var wallet = await _walletRepository.GetByIdAsync(walletId.Value);
            if (wallet != null) return wallet.Currency;
        }

        var defaultWallet = await _walletRepository.GetDefaultAsync(customerId);
        return defaultWallet?.Currency ?? FallbackCurrency;
    }

    private static void EnsureMonthYear(int month, int year)
    {
        if (month is < 1 or > 12)
            throw new ArgumentException("Tháng phải nằm trong khoảng 1-12.");

        if (year is < 2000 or > 2200)
            throw new ArgumentException("Năm không hợp lệ.");
    }

    private static BudgetDto MapBudgetToDto(BudgetEntity budget, decimal spentAmount)
    {
        return new BudgetDto
        {
            Id = budget.Id,
            CustomerId = budget.CustomerId,
            WalletId = budget.WalletId,
            WalletName = budget.Wallet?.Name,
            Name = budget.Name,
            Currency = budget.Currency,
            Amount = budget.Amount,
            SpentAmount = spentAmount,
            RemainingAmount = budget.Amount - spentAmount,
            UsagePercent = budget.Amount == 0
                ? 0
                : Math.Round(spentAmount / budget.Amount * 100, 2),
            Month = budget.Month,
            Year = budget.Year,
            CategoryId = budget.CategoryId,
            CategoryName = budget.Category?.Name,
            IsActive = budget.IsActive,
            CreatedAt = budget.CreatedAt
        };
    }
}
