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

public class TransactionImportTests
{
    private static readonly Guid CustomerId = Guid.NewGuid();
    private static readonly Guid WalletId = Guid.NewGuid();
    private static readonly Guid CategoryId = Guid.NewGuid();

    private readonly ITransactionRepository _transactions = Substitute.For<ITransactionRepository>();
    private readonly IWalletRepository _wallets = Substitute.For<IWalletRepository>();
    private readonly ICategoryRepository _categories = Substitute.For<ICategoryRepository>();
    private readonly IWalletShareRepository _shares = Substitute.For<IWalletShareRepository>();
    private readonly ICurrentUser _currentUser = Substitute.For<ICurrentUser>();

    public TransactionImportTests()
    {
        _currentUser.IsAuthenticated.Returns(true);
        _currentUser.CustomerId.Returns(CustomerId);
        _wallets.GetByIdAsync(WalletId).Returns(new Wallet { Id = WalletId, CustomerId = CustomerId });
        _categories.GetByIdAsync(CategoryId)
            .Returns(new Category { Id = CategoryId, TransactionType = TransactionType.Expense });
        _transactions.GetExistingIdsAsync(Arg.Any<IReadOnlyCollection<Guid>>()).Returns(new HashSet<Guid>());
    }

    private TransactionService CreateService() => new(
        _transactions, _wallets, _categories, _shares,
        Substitute.For<ICustomerRepository>(), Substitute.For<IEventRepository>(),
        Substitute.For<IRecurringRuleRepository>(), new WalletActivityQueue(),
        new ResourceGuard(_currentUser, _wallets, _shares));

    private static CreateTransactionRequest Expense(decimal amount = 1000) => new()
    {
        Id = Guid.NewGuid(),
        WalletId = WalletId,
        CategoryId = CategoryId,
        Amount = amount,
        TransactionType = (int)TransactionType.Expense,
        TransactionDate = new DateTime(2026, 5, 1, 5, 0, 0, DateTimeKind.Utc)
    };

    [Fact]
    public async Task Gửi_lại_thì_bỏ_qua_khoản_đã_ghi()
    {
        var (first, second) = (Expense(), Expense(2000));
        _transactions.GetExistingIdsAsync(Arg.Any<IReadOnlyCollection<Guid>>())
            .Returns(new HashSet<Guid> { first.Id!.Value });

        Assert.Equal(1, await CreateService().ImportAsync([first, second]));
        await _transactions.Received(1).AddRangeAsync(
            Arg.Is<IReadOnlyCollection<Transaction>>(t => t.Count == 1 && t.First().Id == second.Id));
    }

    [Fact]
    public async Task Một_khoản_hỏng_thì_không_ghi_khoản_nào()
    {
        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().ImportAsync([Expense(), Expense(0)]));

        var wrongType = Expense();
        wrongType.TransactionType = (int)TransactionType.Income;
        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().ImportAsync([Expense(), wrongType]));

        var sameId = Expense();
        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().ImportAsync([sameId, sameId]));
        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().ImportAsync([]));

        await _transactions.DidNotReceive().AddRangeAsync(Arg.Any<IReadOnlyCollection<Transaction>>());
    }

    [Fact]
    public async Task Không_nhập_được_vào_ví_của_người_khác()
    {
        _wallets.GetByIdAsync(WalletId).Returns(new Wallet { Id = WalletId, CustomerId = Guid.NewGuid() });

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().ImportAsync([Expense()]));
    }

    [Theory]
    [InlineData("2026-12-24", 25, "2026-11-25", "2026-12-25")]
    [InlineData("2026-12-25", 25, "2026-12-25", "2027-01-25")]
    [InlineData("2027-01-01", 25, "2026-12-25", "2027-01-25")]
    [InlineData("2027-01-01", 1, "2027-01-01", "2027-02-01")]
    public void Tháng_tài_chính_gọi_tên_theo_ngày_đầu(string day, int startDay, string first, string next)
    {
        var month = FinancialMonth.Of(DateOnly.Parse(day), startDay);

        Assert.Equal((DateOnly.Parse(first), DateOnly.Parse(next)), (month.First, month.Next));
        Assert.Equal(month.First.AddMonths(-1), month.Previous.First);
        Assert.Equal(TimeSpan.FromHours(17), DayZone.Vietnam.StartUtc(month.First).TimeOfDay);
    }

    [Fact]
    public void Ngày_bắt_đầu_tháng_chỉ_từ_1_đến_28()
    {
        Assert.Throws<ArgumentException>(() => FinancialMonth.Of(new DateOnly(2026, 1, 1), 0));
        Assert.Throws<ArgumentException>(() => FinancialMonth.Of(new DateOnly(2026, 1, 1), 29));
    }
}
