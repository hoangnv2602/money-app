using DDD.Abstractions.Infrastructure;
using DDD.Budgets;
using DDD.Customers;
using DDD.Devices;
using DDD.Notifications;
using DDD.RecurringRules;
using DDD.Reminders;
using DDD.Transactions;
using DDD.WalletShares;
using Microsoft.Extensions.Logging.Abstractions;
using NSubstitute;

namespace DDD.Application.Tests.Budgets;

public class BudgetAlertTests
{
    private static readonly Guid CustomerId = Guid.NewGuid();

    private readonly IBudgetRepository _budgets = Substitute.For<IBudgetRepository>();
    private readonly ITransactionRepository _transactions = Substitute.For<ITransactionRepository>();
    private readonly ICustomerDeviceRepository _devices = Substitute.For<ICustomerDeviceRepository>();
    private readonly IPushNotificationService _push = Substitute.For<IPushNotificationService>();
    private readonly List<string> _sent = [];

    private readonly Budget _budget = new()
    {
        CustomerId = CustomerId, Name = "Ăn uống", Amount = 5_000_000, Currency = "VND",
        EndDate = new DateTime(2026, 12, 31, 0, 0, 0, DateTimeKind.Utc)
    };

    public BudgetAlertTests()
    {
        _transactions.GetOwnersWithChangesSinceAsync(default).ReturnsForAnyArgs([CustomerId]);
        _budgets.GetActiveForDateAsync(CustomerId, DateTime.UtcNow.Date).Returns([_budget]);
        _budgets.TrySetAlertedLevelAsync(default, default, default).ReturnsForAnyArgs(call =>
        {
            _budget.AlertedLevel = call.ArgAt<BudgetAlertLevel>(2);
            return true;
        });
        _devices.GetActiveByCustomerIdAsync(CustomerId).Returns([new CustomerDevice { FcmToken = "t" }]);
        _push.WhenForAnyArgs(p => p.SendToDeviceTokensAsync(default!, default!, default!))
            .Do(call => _sent.Add($"{call.ArgAt<string>(1)}: {call.ArgAt<string>(2)}"));
    }

    private async Task SpendAsync(decimal spent)
    {
        _transactions.GetSpentAmountsAsync(default!, default!)
            .ReturnsForAnyArgs(new Dictionary<Guid, decimal> { [_budget.Id] = spent });

        await new PushDispatchService(
            Substitute.For<IReminderRepository>(), Substitute.For<IRecurringRuleRepository>(), _devices,
            Substitute.For<IWalletShareRepository>(), Substitute.For<ICustomerRepository>(),
            _budgets, _transactions, Substitute.For<DDD.Wallets.IWalletRepository>(), new WalletActivityQueue(), _push, Substitute.For<IAppNotificationRepository>(),
            NullLogger<PushDispatchService>.Instance).NotifyBudgetAlertsAsync(DateTime.UtcNow);
    }

    [Fact]
    public async Task Mỗi_mức_chỉ_báo_một_lần()
    {
        await SpendAsync(3_749_999);
        Assert.Empty(_sent);

        await SpendAsync(3_750_000);
        await SpendAsync(4_250_000);
        Assert.Equal(["Ngân sách Ăn uống: Đã dùng 75%, còn 1.250.000 đ đến hết ngày 31/12."], _sent);

        await SpendAsync(5_120_000);
        await SpendAsync(6_000_000);
        Assert.Equal(2, _sent.Count);
        Assert.Equal("Ngân sách Ăn uống: Đã vượt 120.000 đ so với hạn mức 5.000.000 đ.", _sent[1]);
    }

    [Fact]
    public async Task Vượt_thẳng_một_lần_thì_chỉ_báo_vượt()
    {
        await SpendAsync(7_000_000);

        Assert.Contains("Đã vượt 2.000.000 đ", Assert.Single(_sent));
    }

    [Fact]
    public async Task Vừa_hết_hạn_mức_thì_chưa_phải_vượt()
    {
        await SpendAsync(5_000_000);

        Assert.Contains("Đã dùng hết hạn mức 5.000.000 đ", Assert.Single(_sent));
        Assert.Equal(BudgetAlertLevel.NearLimit, _budget.AlertedLevel);
    }

    [Fact]
    public async Task Xoá_bớt_khoản_chi_thì_im_lặng_và_lần_chạm_sau_lại_báo()
    {
        await SpendAsync(4_500_000);
        await SpendAsync(1_000_000);
        Assert.Single(_sent);

        await SpendAsync(4_500_000);
        Assert.Equal(2, _sent.Count);
    }

    [Fact]
    public async Task Instance_khác_đã_báo_hoặc_ngân_sách_đang_tắt_thì_không_gửi()
    {
        _budgets.TrySetAlertedLevelAsync(default, default, default).ReturnsForAnyArgs(false);
        await SpendAsync(6_000_000);

        _budgets.TrySetAlertedLevelAsync(default, default, default).ReturnsForAnyArgs(true);
        _budget.IsActive = false;
        await SpendAsync(6_000_000);

        Assert.Empty(_sent);
    }
}
