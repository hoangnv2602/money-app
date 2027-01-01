using DDD.Abstractions;
using DDD.Categories;
using DDD.Common;
using DDD.Customers;
using DDD.Events;
using DDD.Exceptions;
using DDD.Notifications;
using DDD.RecurringRules;
using DDD.Transactions;
using DDD.Wallets;
using DDD.WalletShares;
using NSubstitute;

namespace DDD.Application.Tests.Transactions;

public class TransactionReportTests
{
    private static readonly Guid CustomerId = Guid.NewGuid();
    private static readonly Guid OtherId = Guid.NewGuid();

    private readonly ITransactionRepository _transactions = Substitute.For<ITransactionRepository>();
    private readonly IWalletRepository _wallets = Substitute.For<IWalletRepository>();
    private readonly IWalletShareRepository _shares = Substitute.For<IWalletShareRepository>();
    private readonly ICategoryRepository _categories = Substitute.For<ICategoryRepository>();
    private readonly ICustomerRepository _customers = Substitute.For<ICustomerRepository>();
    private readonly ICurrentUser _currentUser = Substitute.For<ICurrentUser>();

    private readonly Category _food = new() { Id = Guid.NewGuid(), Name = "Ăn uống" };
    private readonly Category _market;

    private readonly Wallet _main = Wallet("VND", 1000);

    public TransactionReportTests()
    {
        _market = new Category { Id = Guid.NewGuid(), Name = "Đi chợ", ParentCategoryId = _food.Id };
        _currentUser.IsAuthenticated.Returns(true);
        _currentUser.CustomerId.Returns(CustomerId);
        _currentUser.UserId.Returns(CustomerId);
        _categories.GetVisibleAsync(CustomerId).Returns([_food, _market]);
        _customers.GetNamesAsync(Arg.Any<IReadOnlyCollection<Guid>>())
            .ReturnsForAnyArgs(new Dictionary<Guid, string> { [OtherId] = "Lan" });
        HasWallets(_main);
        HasRows();
    }

    private static Wallet Wallet(string currency, decimal initial) => new()
    {
        Id = Guid.NewGuid(), CustomerId = CustomerId, Currency = currency, InitialBalance = initial, IsActive = true
    };

    private void HasWallets(params Wallet[] wallets)
    {
        _wallets.GetByCustomerIdAsync(CustomerId).Returns(wallets);
        _wallets.GetMainCurrencyAsync(CustomerId).Returns(wallets[0].Currency);
    }

    private void HasRows(params ReportRow[] rows) => _transactions
        .GetReportRowsAsync(default, default!, default, default, default, default).ReturnsForAnyArgs(rows);

    private TransactionService CreateService() => new(
        _transactions, _wallets, _categories, _shares, _customers, Substitute.For<IEventRepository>(),
        Substitute.For<IRecurringRuleRepository>(), new WalletActivityQueue(),
        new ResourceGuard(_currentUser, _wallets, _shares));

    private Task<ReportDto> Report() => CreateService().GetReportAsync(
        new ReportRequest { From = new DateOnly(2026, 1, 1), To = new DateOnly(2026, 1, 10) });

    [Fact]
    public async Task Danh_mục_con_gộp_vào_cha_và_các_dòng_con_cộng_lại_bằng_cha()
    {
        HasRows(
            new ReportRow(_food.Id, TransactionType.Expense, CustomerId, 100),
            new ReportRow(_market.Id, TransactionType.Expense, CustomerId, 200),
            new ReportRow(null, TransactionType.DebtOut, CustomerId, 100),
            new ReportRow(null, TransactionType.Debt, CustomerId, 50));

        var report = await Report();

        Assert.Equal([("Ăn uống", 300m, 75m), ("Không có danh mục", 100m, 25m)],
            report.Expense.Select(c => (c.Name, c.Amount, c.Percent)));
        Assert.Equal([("Đi chợ", 200m), ("Ăn uống", 100m)],
            report.Expense[0].Children.Select(c => (c.Name, c.Amount)));
        Assert.Empty(report.Expense[1].Children);
        Assert.Equal((50m, 400m, -350m), (report.TotalIncome, report.TotalExpense, report.NetAmount));
        Assert.Equal(40m, report.AverageDailyExpense);
        Assert.Empty(report.Members);
    }

    [Fact]
    public async Task Số_dư_chỉ_gồm_ví_trong_tổng_và_phần_lệch_được_nói_ra()
    {
        var hidden = Wallet("VND", 9000);
        hidden.ExcludeFromTotal = true;
        HasWallets(_main, hidden, Wallet("USD", 7));
        HasRows(new ReportRow(_food.Id, TransactionType.Expense, CustomerId, 100));
        _transactions.GetNetBeforeAsync(
                Arg.Is<IReadOnlyCollection<Guid>>(ids => ids.SequenceEqual(new[] { _main.Id })), Arg.Any<DateTime>())
            .Returns(500m, 300m);

        var report = await Report();

        Assert.Equal((1500m, 1300m, -100m), (report.OpeningBalance, report.ClosingBalance, report.OtherChange));
        Assert.True(report.HasOtherCurrency);
    }

    [Fact]
    public async Task Ví_chung_thì_chia_theo_người_ghi()
    {
        HasRows(
            new ReportRow(_food.Id, TransactionType.Expense, CustomerId, 100),
            new ReportRow(_food.Id, TransactionType.Expense, OtherId, 250));

        Assert.Equal([("Lan", 250m), (null, 100m)], (await Report()).Members.Select(m => (m.Name, m.Expense)));
    }

    [Fact]
    public async Task Dòng_tiền_chia_đúng_kỳ_và_trung_bình_bỏ_kỳ_chưa_tới()
    {
        var today = DayZone.Vietnam.Today(DateTime.UtcNow);
        _transactions.GetCashFlowAsync(default, default!, default, default, default!, default, default).ReturnsForAnyArgs([
            new DailyCashFlowRow(today.AddDays(-20), TransactionType.Expense, 30),
            new DailyCashFlowRow(today.AddDays(-11), TransactionType.Expense, 10),
            new DailyCashFlowRow(today.AddDays(-10), TransactionType.Income, 80)
        ]);

        var flow = await CreateService().GetCashFlowAsync(new CashFlowRequest
        {
            Dates = [today.AddDays(-40), today.AddDays(-20), today.AddDays(-10), today.AddDays(10), today.AddDays(20)]
        });

        Assert.Equal([(0m, 0m), (0m, 40m), (80m, 0m), (0m, 0m)], flow.Periods.Select(p => (p.Income, p.Expense)));
        Assert.Equal(today.AddDays(-11), flow.Periods[1].To);
        Assert.Equal((40m, 20m), (flow.AverageIncome, flow.AverageExpense));
    }

    [Fact]
    public async Task Khoảng_ngày_sai_hoặc_ví_người_khác_thì_bị_từ_chối()
    {
        var service = CreateService();
        var day = new DateOnly(2026, 1, 1);
        var foreign = Guid.NewGuid();
        _wallets.GetByIdAsync(foreign).Returns(new Wallet { Id = foreign, CustomerId = OtherId });

        await Assert.ThrowsAsync<ArgumentException>(
            () => service.GetReportAsync(new ReportRequest { From = day, To = day.AddDays(-1) }));
        await Assert.ThrowsAsync<ArgumentException>(() => service.GetReportAsync(new ReportRequest()));
        await Assert.ThrowsAsync<ArgumentException>(
            () => service.GetCashFlowAsync(new CashFlowRequest { Dates = [day] }));
        await Assert.ThrowsAsync<ArgumentException>(
            () => service.GetCashFlowAsync(new CashFlowRequest { Dates = [day, day] }));
        await Assert.ThrowsAsync<ForbiddenAccessException>(
            () => service.GetReportAsync(new ReportRequest { From = day, To = day, WalletId = foreign }));
        await Assert.ThrowsAsync<ForbiddenAccessException>(
            () => service.GetCashFlowAsync(new CashFlowRequest { Dates = [day, day.AddDays(1)], WalletId = foreign }));
    }
}
