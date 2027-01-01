using DDD.Abstractions;
using DDD.Categories;
using DDD.Common;
using DDD.Exceptions;
using DDD.RecurringRules;
using DDD.Transactions;
using DDD.Wallets;
using NSubstitute;

namespace DDD.Application.Tests.RecurringRules;

/// <summary>
/// Job sinh giao dịch định kỳ. Yêu cầu quan trọng nhất: chạy lại không được nhân đôi tiền.
/// </summary>
public class RecurringRuleServiceTests
{
    private static readonly Guid CustomerId = Guid.Parse("11111111-1111-1111-1111-111111111111");

    private readonly IRecurringRuleRepository _rules = Substitute.For<IRecurringRuleRepository>();
    private readonly ITransactionRepository _transactions = Substitute.For<ITransactionRepository>();
    private readonly IWalletRepository _wallets = Substitute.For<IWalletRepository>();
    private readonly ICategoryRepository _categories = Substitute.For<ICategoryRepository>();
    private readonly ICurrentUser _currentUser = Substitute.For<ICurrentUser>();

    private RecurringRuleService CreateService() =>
        new(_rules, _transactions, _wallets, _categories, new DDD.Notifications.WalletActivityQueue(),
            new ResourceGuard(_currentUser, _wallets, Substitute.For<DDD.WalletShares.IWalletShareRepository>()));

    private void SignedInAsAdmin()
    {
        _currentUser.IsAuthenticated.Returns(true);
        _currentUser.IsAdmin.Returns(true);
        _currentUser.CustomerId.Returns((Guid?)null);
    }

    private RecurringRule DueRule(DateTime nextRun, DateTime? endDate = null, int? dayOfMonth = null)
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new Wallet { Id = walletId, CustomerId = CustomerId });

        return new RecurringRule
        {
            Id = Guid.NewGuid(),
            CustomerId = CustomerId,
            WalletId = walletId,
            CategoryId = Guid.NewGuid(),
            Description = "Tiền nhà",
            Amount = 3_000_000,
            TransactionType = TransactionType.Expense,
            Frequency = RecurrenceFrequency.Monthly,
            DayOfMonth = dayOfMonth ?? nextRun.Day,
            NextRunDate = nextRun,
            EndDate = endDate,
            IsActive = true
        };
    }

    [Fact]
    public async Task Only_admins_may_run_the_job()
    {
        _currentUser.IsAuthenticated.Returns(true);
        _currentUser.IsAdmin.Returns(false);
        _currentUser.CustomerId.Returns(CustomerId);

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().ProcessDueRulesAsync());

        await _rules.DidNotReceive().GetActiveRulesDueAsync(Arg.Any<DateTime>());
    }

    [Fact]
    public async Task A_due_rule_generates_one_transaction_and_moves_to_the_next_period()
    {
        SignedInAsAdmin();
        var occurrence = DateTime.UtcNow.AddDays(-1);
        var rule = DueRule(occurrence);
        _rules.GetActiveRulesDueAsync(Arg.Any<DateTime>()).Returns(new[] { rule });

        var generated = await CreateService().ProcessDueRulesAsync();

        Assert.Single(generated);
        Assert.Equal(occurrence, rule.LastRunDate);
        Assert.True(rule.NextRunDate > occurrence);
        await _transactions.Received(1).AddAsync(Arg.Is<Transaction>(t =>
            t.RecurringRuleId == rule.Id && t.TransactionDate == occurrence));
    }

    /// <summary>
    /// Job chạy lại (retry, hai instance, deploy lỗi giữa chừng) không được sinh giao dịch
    /// thứ hai cho cùng một kỳ.
    /// </summary>
    [Fact]
    public async Task A_period_that_already_has_a_transaction_is_skipped()
    {
        SignedInAsAdmin();
        var occurrence = DateTime.UtcNow.AddDays(-1);
        var rule = DueRule(occurrence);
        _rules.GetActiveRulesDueAsync(Arg.Any<DateTime>()).Returns(new[] { rule });
        _transactions.GetByRecurringRuleOccurrenceAsync(rule.Id, occurrence)
            .Returns(new Transaction { Id = Guid.NewGuid(), RecurringRuleId = rule.Id });

        var generated = await CreateService().ProcessDueRulesAsync();

        Assert.Empty(generated);
        await _transactions.DidNotReceive().AddAsync(Arg.Any<Transaction>());

        // Vẫn phải đẩy lịch tới kỳ sau, nếu không job sẽ kẹt mãi ở kỳ này.
        Assert.True(rule.NextRunDate > occurrence);
    }

    /// <summary>Job ngừng chạy vài tháng thì phải sinh bù từng kỳ, không nhảy cóc.</summary>
    [Fact]
    public async Task Missed_periods_are_caught_up_one_by_one()
    {
        SignedInAsAdmin();
        // Mốc ngày 1 cho kết quả xác định: đúng 3 kỳ đã lỡ tính tới hôm nay.
        var start = new DateTime(DateTime.UtcNow.Year, DateTime.UtcNow.Month, 1, 0, 0, 0, DateTimeKind.Utc)
            .AddMonths(-3);
        var rule = DueRule(start, dayOfMonth: 1);
        _rules.GetActiveRulesDueAsync(Arg.Any<DateTime>()).Returns(new[] { rule });

        var generated = await CreateService().ProcessDueRulesAsync();

        Assert.Equal(4, generated.Count);
        Assert.Equal(start, generated[0].TransactionDate);
        Assert.True(rule.NextRunDate > DateTime.UtcNow);
    }

    /// <summary>
    /// Job nền chạy trong tiến trình, không có request HTTP nên không có admin nào để
    /// kiểm — đường gọi nội bộ này phải chạy được dù không đăng nhập.
    /// </summary>
    [Fact]
    public async Task The_internal_entry_point_runs_without_an_authenticated_caller()
    {
        _currentUser.IsAuthenticated.Returns(false);
        _currentUser.IsAdmin.Returns(false);
        _currentUser.CustomerId.Returns((Guid?)null);

        var occurrence = DateTime.UtcNow.AddDays(-1);
        var rule = DueRule(occurrence);
        _rules.GetActiveRulesDueAsync(Arg.Any<DateTime>()).Returns(new[] { rule });

        var generated = await CreateService().ProcessDueRulesInternalAsync();

        Assert.Single(generated);
        await _transactions.Received(1).AddAsync(Arg.Any<Transaction>());
    }

    [Fact]
    public async Task A_rule_past_its_end_date_is_deactivated()
    {
        SignedInAsAdmin();
        var occurrence = DateTime.UtcNow.AddDays(-1);
        var rule = DueRule(occurrence, endDate: DateTime.UtcNow.AddDays(1));
        _rules.GetActiveRulesDueAsync(Arg.Any<DateTime>()).Returns(new[] { rule });

        await CreateService().ProcessDueRulesAsync();

        Assert.False(rule.IsActive);
        await _rules.Received(1).UpdateAsync(rule);
    }

    [Fact]
    public async Task Hoá_đơn_chia_nhóm_theo_hạn_và_tổng_không_trộn_loại_tiền()
    {
        _wallets.GetMainCurrencyAsync(default).ReturnsForAnyArgs("VND");
        _currentUser.IsAuthenticated.Returns(true);
        _currentUser.CustomerId.Returns(CustomerId);
        var today = DateTime.UtcNow;

        RecurringRule Bill(int days, string currency = "VND", bool active = true)
        {
            var rule = DueRule(today.AddDays(days));
            rule.IsBill = true;
            rule.IsActive = active;
            rule.Wallet = new Wallet { Currency = currency };
            return rule;
        }

        RecurringRule[] rules =
            [Bill(30), Bill(7), Bill(0, "USD"), Bill(-1), Bill(-1, active: false), DueRule(today)];
        _rules.GetByCustomerIdAsync(CustomerId).Returns(rules);

        var groups = await CreateService().GetMyBillsAsync();

        Assert.Equal(["overdue", "soon", "later", "finished"], groups.Select(g => g.Key));
        Assert.Equal([0, 7], groups[1].Bills.Select(b => b.DaysUntilNextRun));
        Assert.Equal([("VND", 3_000_000m), ("USD", 3_000_000m)], groups[1].Totals.Select(t => (t.Currency, t.Amount)));
        Assert.Empty(groups[3].Totals);
    }
}
