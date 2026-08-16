using DDD.Application.Budget;
using DDD.Application.Common;
using DDD.Application.Contracts.Abstractions;
using DDD.Application.Contracts.Budget;
using DDD.Application.Contracts.Exceptions;
using DDD.Domain.Interfaces.Repositories;
using NSubstitute;
using BudgetEntity = DDD.Domain.Entities.Budget;
using WalletEntity = DDD.Domain.Entities.Wallet;

namespace DDD.Application.Tests.Budget;

/// <summary>
/// Ngân sách thuộc về người dùng, không thuộc ví, và số đã tiêu luôn được tính lại
/// từ giao dịch chứ không đọc từ một cột lưu sẵn.
/// </summary>
public class BudgetServiceTests
{
    private static readonly Guid CustomerId = Guid.Parse("11111111-1111-1111-1111-111111111111");
    private static readonly Guid OtherCustomerId = Guid.Parse("22222222-2222-2222-2222-222222222222");

    private readonly IBudgetRepository _budgets = Substitute.For<IBudgetRepository>();
    private readonly ITransactionRepository _transactions = Substitute.For<ITransactionRepository>();
    private readonly IWalletRepository _wallets = Substitute.For<IWalletRepository>();
    private readonly ICurrentUser _currentUser = Substitute.For<ICurrentUser>();

    public BudgetServiceTests()
    {
        _currentUser.IsAuthenticated.Returns(true);
        _currentUser.IsAdmin.Returns(false);
        _currentUser.CustomerId.Returns(CustomerId);
    }

    private BudgetService CreateService() =>
        new(_budgets, _transactions, _wallets, new ResourceGuard(_currentUser, _wallets));

    [Fact]
    public async Task Create_binds_the_budget_to_the_caller_not_to_a_wallet()
    {
        var request = new CreateBudgetRequest
        {
            Name = "Ăn uống",
            Currency = "VND",
            Amount = 5_000_000,
            Month = 8,
            Year = 2026,
            CategoryId = Guid.NewGuid()
        };

        var budget = await CreateService().CreateAsync(request);

        Assert.Equal(CustomerId, budget.CustomerId);
        Assert.Null(budget.WalletId);
        await _budgets.Received(1).AddAsync(
            Arg.Is<BudgetEntity>(b => b.CustomerId == CustomerId && b.WalletId == null));
    }

    [Fact]
    public async Task Create_rejects_a_duplicate_for_the_same_category_and_month()
    {
        var categoryId = Guid.NewGuid();
        _budgets.FindDuplicateAsync(CustomerId, categoryId, null, "VND", 8, 2026)
            .Returns(new BudgetEntity { Id = Guid.NewGuid() });

        var request = new CreateBudgetRequest
        {
            Name = "Ăn uống",
            Currency = "VND",
            Amount = 1_000_000,
            Month = 8,
            Year = 2026,
            CategoryId = categoryId
        };

        await Assert.ThrowsAsync<InvalidOperationException>(() => CreateService().CreateAsync(request));

        await _budgets.DidNotReceive().AddAsync(Arg.Any<BudgetEntity>());
    }

    [Fact]
    public async Task Create_rejects_an_invalid_month()
    {
        var request = new CreateBudgetRequest { Name = "Sai tháng", Amount = 1000, Month = 13, Year = 2026 };

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateAsync(request));
    }

    [Fact]
    public async Task Create_refuses_a_wallet_owned_by_someone_else()
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new WalletEntity { Id = walletId, CustomerId = OtherCustomerId });

        var request = new CreateBudgetRequest
        {
            Name = "Ví người khác",
            Amount = 1000,
            Month = 8,
            Year = 2026,
            WalletId = walletId
        };

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().CreateAsync(request));

        await _budgets.DidNotReceive().AddAsync(Arg.Any<BudgetEntity>());
    }

    [Fact]
    public async Task Spent_amount_comes_from_the_transactions_of_the_month()
    {
        var budgetId = Guid.NewGuid();
        var categoryId = Guid.NewGuid();
        _budgets.GetByIdAsync(budgetId).Returns(new BudgetEntity
        {
            Id = budgetId,
            CustomerId = CustomerId,
            CategoryId = categoryId,
            Name = "Ăn uống",
            Currency = "VND",
            Amount = 5_000_000,
            Month = 8,
            Year = 2026
        });
        _transactions.GetSpentAmountAsync(CustomerId, null, categoryId, 8, 2026, "VND").Returns(2_000_000m);

        var budget = await CreateService().GetByIdAsync(budgetId);

        Assert.Equal(2_000_000m, budget!.SpentAmount);
        Assert.Equal(3_000_000m, budget.RemainingAmount);
        Assert.Equal(40m, budget.UsagePercent);
    }

    [Fact]
    public async Task Overspending_shows_a_negative_remainder()
    {
        var budgetId = Guid.NewGuid();
        _budgets.GetByIdAsync(budgetId).Returns(new BudgetEntity
        {
            Id = budgetId,
            CustomerId = CustomerId,
            Name = "Ăn uống",
            Currency = "VND",
            Amount = 1_000_000,
            Month = 8,
            Year = 2026
        });
        _transactions.GetSpentAmountAsync(CustomerId, null, null, 8, 2026, "VND").Returns(1_500_000m);

        var budget = await CreateService().GetByIdAsync(budgetId);

        Assert.Equal(-500_000m, budget!.RemainingAmount);
        Assert.Equal(150m, budget.UsagePercent);
    }

    /// <summary>
    /// Số đã tiêu chỉ được cộng từ ví cùng loại tiền: 40 USD không thể cộng vào hạn mức
    /// tính bằng VND. Service phải truyền currency của ngân sách xuống repository.
    /// </summary>
    [Fact]
    public async Task Spent_amount_is_scoped_to_the_currency_of_the_budget()
    {
        var budgetId = Guid.NewGuid();
        _budgets.GetByIdAsync(budgetId).Returns(new BudgetEntity
        {
            Id = budgetId,
            CustomerId = CustomerId,
            Name = "Chi tiêu USD",
            Currency = "USD",
            Amount = 500,
            Month = 8,
            Year = 2026
        });
        _transactions.GetSpentAmountAsync(CustomerId, null, null, 8, 2026, "USD").Returns(40m);

        var budget = await CreateService().GetByIdAsync(budgetId);

        Assert.Equal("USD", budget!.Currency);
        Assert.Equal(40m, budget.SpentAmount);
        await _transactions.Received(1).GetSpentAmountAsync(
            CustomerId, null, null, 8, 2026, "USD");
        await _transactions.DidNotReceive().GetSpentAmountAsync(
            CustomerId, null, null, 8, 2026, "VND");
    }

    /// <summary>Không truyền currency thì lấy theo ví được bó vào ngân sách.</summary>
    [Fact]
    public async Task Currency_defaults_to_the_wallet_it_is_bound_to()
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new WalletEntity
        {
            Id = walletId,
            CustomerId = CustomerId,
            Currency = "USD"
        });

        var budget = await CreateService().CreateAsync(new CreateBudgetRequest
        {
            Name = "Mua sắm nước ngoài",
            Amount = 500,
            Month = 8,
            Year = 2026,
            WalletId = walletId
        });

        Assert.Equal("USD", budget.Currency);
        await _budgets.Received(1).AddAsync(Arg.Is<BudgetEntity>(b => b.Currency == "USD"));
    }

    /// <summary>Ngân sách cho mọi ví thì lấy theo loại tiền của ví mặc định.</summary>
    [Fact]
    public async Task Currency_falls_back_to_the_default_wallet()
    {
        _wallets.GetDefaultAsync(CustomerId).Returns(new WalletEntity
        {
            Id = Guid.NewGuid(),
            CustomerId = CustomerId,
            Currency = "VND",
            IsDefault = true
        });

        var budget = await CreateService().CreateAsync(new CreateBudgetRequest
        {
            Name = "Tổng chi tiêu",
            Amount = 10_000_000,
            Month = 8,
            Year = 2026
        });

        Assert.Equal("VND", budget.Currency);
    }

    [Fact]
    public async Task A_budget_of_another_customer_is_refused()
    {
        var budgetId = Guid.NewGuid();
        _budgets.GetByIdAsync(budgetId).Returns(new BudgetEntity
        {
            Id = budgetId,
            CustomerId = OtherCustomerId,
            Amount = 1000,
            Month = 8,
            Year = 2026
        });

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().GetByIdAsync(budgetId));
    }

    [Fact]
    public async Task Delete_checks_ownership()
    {
        var budgetId = Guid.NewGuid();
        _budgets.GetByIdAsync(budgetId).Returns(new BudgetEntity
        {
            Id = budgetId,
            CustomerId = OtherCustomerId,
            Amount = 1000
        });

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().DeleteAsync(budgetId));

        await _budgets.DidNotReceive().DeleteAsync(Arg.Any<Guid>());
    }
}
