using DDD.Abstractions;
using DDD.Budgets;
using DDD.Common;
using DDD.Exceptions;
using DDD.Transactions;
using DDD.Wallets;
using NSubstitute;

namespace DDD.Application.Tests.Budgets;

/// <summary>
/// Ngân sách thuộc về người dùng, không thuộc ví, và số đã tiêu luôn được tính lại
/// từ giao dịch chứ không đọc từ một cột lưu sẵn.
/// </summary>
public class BudgetServiceTests
{
    private static readonly Guid CustomerId = Guid.Parse("11111111-1111-1111-1111-111111111111");
    private static readonly Guid OtherCustomerId = Guid.Parse("22222222-2222-2222-2222-222222222222");

    private static readonly DateTime MonthStart = new(2026, 8, 1, 0, 0, 0, DateTimeKind.Utc);
    private static readonly DateTime MonthEnd = new(2026, 8, 31, 0, 0, 0, DateTimeKind.Utc);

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
        new(_budgets, _transactions, _wallets, new ResourceGuard(_currentUser, _wallets, Substitute.For<DDD.WalletShares.IWalletShareRepository>()));

    private static CreateBudgetRequest MonthlyRequest(
        string name, decimal amount, Guid? categoryId = null, Guid? walletId = null, string? currency = null) =>
        new()
        {
            Name = name,
            Amount = amount,
            CategoryId = categoryId,
            WalletId = walletId,
            Currency = currency,
            PeriodType = (int)BudgetPeriodType.Month,
            ReferenceDate = MonthStart,
        };

    [Fact]
    public async Task Create_binds_the_budget_to_the_caller_not_to_a_wallet()
    {
        var request = MonthlyRequest("Ăn uống", 5_000_000, categoryId: Guid.NewGuid(), currency: "VND");

        var budget = await CreateService().CreateAsync(request);

        Assert.Equal(CustomerId, budget.CustomerId);
        Assert.Null(budget.WalletId);
        await _budgets.Received(1).AddAsync(
            Arg.Is<Budget>(b => b.CustomerId == CustomerId && b.WalletId == null));
    }

    /// <summary>Kỳ theo lịch (không phải Custom) được server tự căn về đúng ranh giới tháng.</summary>
    [Fact]
    public async Task Create_resolves_the_month_period_from_the_reference_date()
    {
        var budget = await CreateService().CreateAsync(MonthlyRequest("Ăn uống", 1_000_000));

        Assert.Equal((int)BudgetPeriodType.Month, budget.PeriodType);
        Assert.Equal(MonthStart, budget.StartDate);
        Assert.Equal(MonthEnd, budget.EndDate);
    }

    [Fact]
    public async Task Create_rejects_a_budget_whose_period_overlaps_an_existing_one()
    {
        var categoryId = Guid.NewGuid();
        _budgets.FindOverlappingAsync(Arg.Is<Budget>(b => b.CategoryId == categoryId && b.Currency == "VND"), MonthStart, MonthEnd)
            .Returns(new Budget { Id = Guid.NewGuid(), StartDate = MonthStart, EndDate = MonthEnd });

        var request = MonthlyRequest("Ăn uống", 1_000_000, categoryId: categoryId, currency: "VND");

        await Assert.ThrowsAsync<InvalidOperationException>(() => CreateService().CreateAsync(request));

        await _budgets.DidNotReceive().AddAsync(Arg.Any<Budget>());
    }

    [Fact]
    public async Task Create_rejects_an_invalid_period_type()
    {
        var request = MonthlyRequest("Sai loại kỳ", 1000);
        request.PeriodType = 99;

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateAsync(request));
    }

    /// <summary>Kỳ tuỳ chỉnh bắt buộc có đủ ngày bắt đầu/kết thúc, và kết thúc phải sau bắt đầu.</summary>
    [Fact]
    public async Task Create_rejects_a_custom_period_missing_dates()
    {
        var request = new CreateBudgetRequest
        {
            Name = "Tuỳ chỉnh thiếu ngày", Amount = 1000, PeriodType = (int)BudgetPeriodType.Custom
        };

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateAsync(request));
    }

    [Fact]
    public async Task Create_accepts_a_custom_period_with_explicit_dates()
    {
        var start = new DateTime(2026, 8, 15, 0, 0, 0, DateTimeKind.Utc);
        var end = new DateTime(2026, 8, 20, 0, 0, 0, DateTimeKind.Utc);

        var request = new CreateBudgetRequest
        {
            Name = "Chuyến đi", Amount = 2_000_000, Currency = "VND",
            PeriodType = (int)BudgetPeriodType.Custom, StartDate = start, EndDate = end
        };

        var budget = await CreateService().CreateAsync(request);

        Assert.Equal(start, budget.StartDate);
        Assert.Equal(end, budget.EndDate);
    }

    [Fact]
    public async Task Create_refuses_a_wallet_owned_by_someone_else()
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new Wallet { Id = walletId, CustomerId = OtherCustomerId });

        var request = MonthlyRequest("Ví người khác", 1000, walletId: walletId);

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().CreateAsync(request));

        await _budgets.DidNotReceive().AddAsync(Arg.Any<Budget>());
    }

    [Fact]
    public async Task Spent_amount_comes_from_the_transactions_of_the_period()
    {
        var budgetId = Guid.NewGuid();
        var categoryId = Guid.NewGuid();
        _budgets.GetByIdAsync(budgetId).Returns(new Budget
        {
            Id = budgetId,
            CustomerId = CustomerId,
            CategoryId = categoryId,
            Name = "Ăn uống",
            Currency = "VND",
            Amount = 5_000_000,
            StartDate = MonthStart,
            EndDate = MonthEnd,
        });
        _transactions.GetSpentAmountAsync(Arg.Is<Budget>(b => b.CategoryId == categoryId))
            .Returns(2_000_000m);

        var budget = await CreateService().GetByIdAsync(budgetId);

        Assert.Equal(2_000_000m, budget!.SpentAmount);
        Assert.Equal(3_000_000m, budget.RemainingAmount);
        Assert.Equal(40m, budget.UsagePercent);
    }

    [Fact]
    public async Task Overspending_shows_a_negative_remainder()
    {
        var budgetId = Guid.NewGuid();
        _budgets.GetByIdAsync(budgetId).Returns(new Budget
        {
            Id = budgetId,
            CustomerId = CustomerId,
            Name = "Ăn uống",
            Currency = "VND",
            Amount = 1_000_000,
            StartDate = MonthStart,
            EndDate = MonthEnd,
        });
        _transactions.GetSpentAmountAsync(Arg.Is<Budget>(b => b.Id == budgetId)).Returns(1_500_000m);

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
        _budgets.GetByIdAsync(budgetId).Returns(new Budget
        {
            Id = budgetId,
            CustomerId = CustomerId,
            Name = "Chi tiêu USD",
            Currency = "USD",
            Amount = 500,
            StartDate = MonthStart,
            EndDate = MonthEnd,
        });
        _transactions.GetSpentAmountAsync(Arg.Is<Budget>(b => b.Currency == "USD")).Returns(40m);

        var budget = await CreateService().GetByIdAsync(budgetId);

        Assert.Equal("USD", budget!.Currency);
        Assert.Equal(40m, budget.SpentAmount);
    }

    /// <summary>Không truyền currency thì lấy theo ví được bó vào ngân sách.</summary>
    [Fact]
    public async Task Currency_defaults_to_the_wallet_it_is_bound_to()
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new Wallet
        {
            Id = walletId,
            CustomerId = CustomerId,
            Currency = "USD"
        });

        var budget = await CreateService().CreateAsync(MonthlyRequest("Mua sắm nước ngoài", 500, walletId: walletId));

        Assert.Equal("USD", budget.Currency);
        await _budgets.Received(1).AddAsync(Arg.Is<Budget>(b => b.Currency == "USD"));
    }

    /// <summary>Ngân sách cho mọi ví thì lấy theo loại tiền của ví mặc định.</summary>
    [Fact]
    public async Task Currency_falls_back_to_the_default_wallet()
    {
        _wallets.GetDefaultAsync(CustomerId).Returns(new Wallet
        {
            Id = Guid.NewGuid(),
            CustomerId = CustomerId,
            Currency = "VND",
            IsDefault = true
        });

        var budget = await CreateService().CreateAsync(MonthlyRequest("Tổng chi tiêu", 10_000_000));

        Assert.Equal("VND", budget.Currency);
    }

    [Fact]
    public async Task A_budget_of_another_customer_is_refused()
    {
        var budgetId = Guid.NewGuid();
        _budgets.GetByIdAsync(budgetId).Returns(new Budget
        {
            Id = budgetId,
            CustomerId = OtherCustomerId,
            Amount = 1000,
            StartDate = MonthStart,
            EndDate = MonthEnd,
        });

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().GetByIdAsync(budgetId));
    }

    [Fact]
    public async Task Delete_checks_ownership()
    {
        var budgetId = Guid.NewGuid();
        _budgets.GetByIdAsync(budgetId).Returns(new Budget
        {
            Id = budgetId,
            CustomerId = OtherCustomerId,
            Amount = 1000
        });

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().DeleteAsync(budgetId));

        await _budgets.DidNotReceive().DeleteAsync(Arg.Any<Guid>());
    }

    /// <summary>
    /// Hết kỳ mà chưa sinh kỳ kế tiếp thì job nền phải tạo một bản ghi ngân sách mới,
    /// cùng tháng kế tiếp, và đánh dấu kỳ cũ đã sinh xong để không chạy lại lần nữa.
    /// </summary>
    [Fact]
    public async Task Recurring_budget_spawns_the_next_period_when_due()
    {
        var due = new Budget
        {
            Id = Guid.NewGuid(),
            CustomerId = CustomerId,
            Name = "Ăn uống",
            Currency = "VND",
            Amount = 4_000_000,
            PeriodType = BudgetPeriodType.Month,
            StartDate = MonthStart,
            EndDate = MonthEnd,
            IsRecurring = true,
            IsActive = true,
        };

        _budgets.GetDueForRecurrenceAsync(Arg.Any<DateTime>()).Returns([due]);
        _budgets.TryAddAsync(Arg.Any<Budget>()).Returns(true);

        await CreateService().ProcessRecurringBudgetsInternalAsync();

        var nextStart = MonthStart.AddMonths(1);
        var nextEnd = nextStart.AddMonths(1).AddDays(-1);

        await _budgets.Received(1).TryAddAsync(Arg.Is<Budget>(b =>
            b.StartDate == nextStart && b.EndDate == nextEnd && b.IsRecurring && b.Amount == 4_000_000));
        await _budgets.Received(1).UpdateAsync(Arg.Is<Budget>(b => b.Id == due.Id && b.HasRecurredForward));
    }

    /// <summary>
    /// Xem ngân sách là thao tác đọc: bấm tới một tháng xa không được sinh ra bản ghi nào.
    /// </summary>
    [Fact]
    public async Task GetForDateAsync_never_writes()
    {
        var farFuture = new DateTime(2099, 9, 15, 0, 0, 0, DateTimeKind.Utc);
        _budgets.GetActiveForDateAsync(CustomerId, farFuture, null).Returns([]);

        await CreateService().GetForDateAsync(farFuture);

        await _budgets.DidNotReceive().AddAsync(Arg.Any<Budget>());
        await _budgets.DidNotReceive().TryAddAsync(Arg.Any<Budget>());
        await _budgets.DidNotReceive().UpdateAsync(Arg.Any<Budget>());
    }

    /// <summary>Giữa ngày cuối kỳ thì ngân sách vẫn còn hiệu lực — phải hỏi theo ngày, không theo giờ.</summary>
    [Fact]
    public async Task GetForDateAsync_compares_whole_days()
    {
        _budgets.GetActiveForDateAsync(CustomerId, Arg.Any<DateTime>(), null).Returns([]);

        await CreateService().GetForDateAsync(MonthEnd.AddHours(9));

        await _budgets.Received(1).GetActiveForDateAsync(CustomerId, MonthEnd, null);
    }

    /// <summary>
    /// Instance khác chèn trước đúng kỳ đó thì bỏ qua, không đánh dấu và không ném lỗi —
    /// một ngân sách tranh chấp không được làm hỏng cả lượt job.
    /// </summary>
    [Fact]
    public async Task Recurring_budget_backs_off_when_another_instance_wins_the_race()
    {
        var due = new Budget
        {
            Id = Guid.NewGuid(),
            CustomerId = CustomerId,
            Currency = "VND",
            Amount = 4_000_000,
            PeriodType = BudgetPeriodType.Month,
            StartDate = MonthStart,
            EndDate = MonthEnd,
            IsRecurring = true,
            IsActive = true,
        };
        _budgets.GetDueForRecurrenceAsync(Arg.Any<DateTime>()).Returns([due]);
        _budgets.TryAddAsync(Arg.Any<Budget>()).Returns(false);

        await CreateService().ProcessRecurringBudgetsInternalAsync();

        await _budgets.Received(1).TryAddAsync(Arg.Any<Budget>());
        Assert.False(due.HasRecurredForward);
    }

    /// <summary>Job chạy lại sau khi đã sinh kỳ kế tiếp thì không được tạo bản sao thứ hai.</summary>
    [Fact]
    public async Task Recurring_budget_is_not_duplicated_on_a_re_run()
    {
        var due = new Budget
        {
            Id = Guid.NewGuid(),
            CustomerId = CustomerId,
            Currency = "VND",
            Amount = 4_000_000,
            PeriodType = BudgetPeriodType.Month,
            StartDate = MonthStart,
            EndDate = MonthEnd,
            IsRecurring = true,
            HasRecurredForward = true,
            IsActive = true,
        };

        _budgets.GetDueForRecurrenceAsync(Arg.Any<DateTime>()).Returns([due]);

        await CreateService().ProcessRecurringBudgetsInternalAsync();

        await _budgets.DidNotReceive().TryAddAsync(Arg.Any<Budget>());
    }

    [Fact]
    public async Task Đổi_hạn_mức_thì_mức_đã_cảnh_báo_tính_lại_còn_đổi_tên_thì_giữ_nguyên()
    {
        var budget = new Budget
        {
            CustomerId = CustomerId, Name = "Ăn uống", Amount = 1000, AlertedLevel = BudgetAlertLevel.Exceeded,
            StartDate = MonthStart, EndDate = MonthEnd
        };
        _budgets.GetByIdAsync(budget.Id).Returns(budget);
        _transactions.GetSpentAmountAsync(default!)
            .ReturnsForAnyArgs(1100m);

        await CreateService().UpdateAsync(budget.Id, new UpdateBudgetRequest { Name = "Ăn" });
        Assert.Equal(BudgetAlertLevel.Exceeded, budget.AlertedLevel);

        await CreateService().UpdateAsync(budget.Id, new UpdateBudgetRequest { Amount = 5000 });
        Assert.Equal(BudgetAlertLevel.None, budget.AlertedLevel);
    }

    [Fact]
    public async Task Nhiều_danh_mục_chung_một_hạn_mức_và_kỳ_sau_vẫn_giữ_đủ()
    {
        var (food, coffee) = (Guid.NewGuid(), Guid.NewGuid());
        Budget? saved = null;
        await _budgets.AddAsync(Arg.Do<Budget>(b => saved = b));

        var request = MonthlyRequest("Ăn uống, Cà phê", 5_000_000, categoryId: food, currency: "VND");
        request.ExtraCategoryIds = [coffee, food];
        request.IsRecurring = true;
        await CreateService().CreateAsync(request);

        Assert.Equal([food, coffee], saved!.CategoryIds);

        Budget? next = null;
        _budgets.GetDueForRecurrenceAsync(default).ReturnsForAnyArgs([saved]);
        await _budgets.TryAddAsync(Arg.Do<Budget>(b => next ??= b));
        await CreateService().ProcessRecurringBudgetsInternalAsync();

        Assert.Equal([food, coffee], next!.CategoryIds);
    }

    [Fact]
    public async Task Ngân_sách_còn_lại_không_đi_kèm_danh_mục()
    {
        var request = MonthlyRequest("Còn lại", 1_000_000, categoryId: Guid.NewGuid(), currency: "VND");
        request.IsRemaining = true;

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateAsync(request));
    }

    [Theory]
    [InlineData(10, 7, 25, 8, 24)]
    [InlineData(25, 8, 25, 9, 24)]
    public async Task Tháng_bắt_đầu_từ_ngày_nhận_lương(int day, int startMonth, int startDay, int endMonth, int endDay)
    {
        var request = MonthlyRequest("Tổng", 1_000_000, currency: "VND");
        request.MonthStartDay = 25;
        request.ReferenceDate = new DateTime(2026, 8, day, 0, 0, 0, DateTimeKind.Utc);

        var budget = await CreateService().CreateAsync(request);

        Assert.Equal((startMonth, startDay), (budget.StartDate.Month, budget.StartDate.Day));
        Assert.Equal((endMonth, endDay), (budget.EndDate.Month, budget.EndDate.Day));
        var (start, end) = new Budget { StartDate = budget.StartDate, EndDate = budget.EndDate }.CalculateNextPeriod();
        Assert.Equal(budget.EndDate.AddDays(1), start);
        Assert.Equal(start.AddMonths(1).AddDays(-1), end);
    }

    [Fact]
    public async Task Ngày_bắt_đầu_tháng_mà_tháng_2_không_có_thì_từ_chối()
    {
        var request = MonthlyRequest("Tổng", 1_000_000, currency: "VND");
        request.MonthStartDay = 29;

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateAsync(request));
    }

    [Fact]
    public void Hai_ngân_sách_trùng_khi_có_chung_một_danh_mục()
    {
        var (food, coffee, travel) = (Guid.NewGuid(), Guid.NewGuid(), Guid.NewGuid());
        Budget Of(params Guid[] ids) => new()
        {
            CategoryId = ids.Length > 0 ? ids[0] : null, ExtraCategoryIds = ids.Skip(1).ToList()
        };

        Assert.True(Of(food, coffee).SharesScopeWith(Of(coffee)));
        Assert.False(Of(food, coffee).SharesScopeWith(Of(travel)));
        Assert.True(Of().SharesScopeWith(Of()));
        Assert.False(Of().SharesScopeWith(Of(food)));
        Assert.False(Of().SharesScopeWith(new Budget { IsRemaining = true }));
        Assert.False(Of(food).SharesScopeWith(new Budget { CategoryId = food, Currency = "USD" }));
    }
}
