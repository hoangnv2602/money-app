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

public class TransactionSearchTests
{
    private static readonly Guid CustomerId = Guid.NewGuid();

    private readonly ITransactionRepository _transactions = Substitute.For<ITransactionRepository>();
    private readonly IWalletRepository _wallets = Substitute.For<IWalletRepository>();
    private readonly IEventRepository _events = Substitute.For<IEventRepository>();
    private readonly IWalletShareRepository _shares = Substitute.For<IWalletShareRepository>();
    private readonly ICurrentUser _currentUser = Substitute.For<ICurrentUser>();

    public TransactionSearchTests()
    {
        _wallets.GetMainCurrencyAsync(default).ReturnsForAnyArgs("VND");
        _currentUser.IsAuthenticated.Returns(true);
        _currentUser.CustomerId.Returns(CustomerId);
    }

    private TransactionService CreateService() => new(
        _transactions, _wallets, Substitute.For<ICategoryRepository>(), _shares,
        Substitute.For<ICustomerRepository>(), _events,
        Substitute.For<IRecurringRuleRepository>(), new WalletActivityQueue(),
        new ResourceGuard(_currentUser, _wallets, _shares));

    [Fact]
    public async Task Tổng_kết_quả_tách_loại_tiền_và_báo_có_dòng_không_tính()
    {
        _transactions.GetSearchTotalsAsync(Arg.Any<TransactionSearchFilter>()).Returns([
            new CashFlowRow("USD", TransactionType.Expense, false, 40, 1),
            new CashFlowRow("VND", TransactionType.Expense, false, 100, 2),
            new CashFlowRow("VND", TransactionType.DebtOut, false, 30, 1),
            new CashFlowRow("VND", TransactionType.Income, false, 500, 1),
            new CashFlowRow("VND", TransactionType.Expense, true, 7, 1),
            new CashFlowRow("VND", TransactionType.TransferIn, false, 9, 1)
        ]);

        var totals = await CreateService().GetSearchTotalsAsync(new SearchTransactionsRequest());

        Assert.Equal(7, totals.TransactionCount);
        Assert.True(totals.HasUncounted);
        Assert.Equal([("VND", 500m, 130m), ("USD", 0m, 40m)],
            totals.Totals.Select(t => (t.Currency, t.Income, t.Expense)));
    }

    /// <summary>Chủ ví có thể có khoản cùng sự kiện ở ví khác; người được chia sẻ chỉ thấy khoản trong ví đó.</summary>
    [Fact]
    public async Task Sự_kiện_của_người_khác_chỉ_tìm_trong_ví_được_chia_sẻ()
    {
        var (owner, walletId, eventId) = (Guid.NewGuid(), Guid.NewGuid(), Guid.NewGuid());
        _wallets.GetByIdAsync(walletId).Returns(new Wallet { Id = walletId, CustomerId = owner });
        _events.GetByIdAsync(eventId).Returns(new Event { Id = eventId, CustomerId = owner, WalletId = walletId });
        _transactions.GetSearchTotalsAsync(Arg.Any<TransactionSearchFilter>()).Returns([]);
        var request = new SearchTransactionsRequest { EventId = eventId };

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().GetSearchTotalsAsync(request));

        _shares.GetPermissionAsync(walletId, CustomerId).Returns(WalletSharePermission.View);
        await CreateService().GetSearchTotalsAsync(request);
        await _transactions.Received(1).GetSearchTotalsAsync(Arg.Is<TransactionSearchFilter>(f =>
            f.CustomerId == owner && f.WalletId == walletId && f.EventId == eventId));
    }

    [Fact]
    public async Task Không_tìm_được_trong_ví_của_người_khác()
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new Wallet { Id = walletId, CustomerId = Guid.NewGuid() });

        await Assert.ThrowsAsync<ForbiddenAccessException>(
            () => CreateService().SearchAsync(new SearchTransactionsRequest { WalletId = walletId }));
        await Assert.ThrowsAsync<ForbiddenAccessException>(
            () => CreateService().GetCalendarAsync(12, 2026, walletId));
    }

    [Fact]
    public async Task Điều_kiện_ngược_hoặc_lạ_thì_báo_lỗi()
    {
        var service = CreateService();

        await Assert.ThrowsAsync<ArgumentException>(
            () => service.SearchAsync(new SearchTransactionsRequest { MinAmount = 5, MaxAmount = 1 }));
        await Assert.ThrowsAsync<ArgumentException>(
            () => service.SearchAsync(new SearchTransactionsRequest { Type = "abc" }));
        await Assert.ThrowsAsync<ArgumentException>(() => service.GetCalendarAsync(13, 2026));
    }

    [Fact]
    public async Task Lịch_cộng_dồn_số_dư_và_không_trộn_loại_tiền()
    {
        _wallets.GetByCustomerIdAsync(CustomerId).Returns([
            new Wallet { CustomerId = CustomerId, Currency = "VND", InitialBalance = 1000 },
            new Wallet { CustomerId = CustomerId, Currency = "USD", InitialBalance = 99 }
        ]);
        _transactions.GetNetBeforeAsync(CustomerId, null, "VND", Arg.Any<DateTime>()).Returns(500m);
        _transactions.GetDailyFlowAsync(CustomerId, null, Arg.Any<DateTime>(), Arg.Any<DateTime>(), Arg.Any<DayZone>()).Returns([
            new DailyFlowRow(new DateOnly(2026, 3, 9), "USD", TransactionType.Expense, 40, 1),
            new DailyFlowRow(new DateOnly(2026, 3, 5), "VND", TransactionType.Expense, 200, 2),
            new DailyFlowRow(new DateOnly(2026, 3, 5), "VND", TransactionType.Income, 50, 1)
        ]);

        var calendar = await CreateService().GetCalendarAsync(3, 2026);

        Assert.Equal("VND", calendar.Currency);
        Assert.True(calendar.HasOtherCurrency);
        Assert.Equal([(5, 3, -150m, 1350m), (9, 1, null, 1350m)],
            calendar.Days.Select(d => (d.Date.Day, d.TransactionCount, d.Net, d.EndBalance)));
        // Tháng Ba ở Việt Nam bắt đầu lúc 17 giờ ngày cuối tháng Hai theo UTC.
        await _transactions.Received(1).GetDailyFlowAsync(
            CustomerId, null,
            new DateTime(2026, 2, 28, 17, 0, 0, DateTimeKind.Utc),
            new DateTime(2026, 3, 31, 17, 0, 0, DateTimeKind.Utc),
            DayZone.Vietnam);
    }

    [Fact]
    public async Task Ngày_chưa_tới_thì_không_có_số_dư()
    {
        var future = DateOnly.FromDateTime(DateTime.UtcNow).AddMonths(2);
        _wallets.GetByCustomerIdAsync(CustomerId).Returns([]);
        _transactions.GetDailyFlowAsync(CustomerId, null, Arg.Any<DateTime>(), Arg.Any<DateTime>(), Arg.Any<DayZone>())
            .Returns([new DailyFlowRow(future, "VND", TransactionType.Expense, 5, 1)]);

        var calendar = await CreateService().GetCalendarAsync(future.Month, future.Year);

        Assert.Null(Assert.Single(calendar.Days).EndBalance);
    }

    [Theory]
    [InlineData("ca phe", true)]
    [InlineData("CÀ PHÊ", true)]
    [InlineData("dien", true)]
    [InlineData("cá phê", false)]
    public void Gõ_không_dấu_vẫn_tìm_ra(string keyword, bool found) =>
        Assert.Equal(found, VietnameseText.Contains(["Cà phê sáng", null, "Tiền Điện"], keyword));
}
