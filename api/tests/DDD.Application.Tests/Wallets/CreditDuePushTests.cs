using DDD.Abstractions.Infrastructure;
using DDD.Budgets;
using DDD.Customers;
using DDD.Devices;
using DDD.Notifications;
using DDD.RecurringRules;
using DDD.Reminders;
using DDD.Transactions;
using DDD.Wallets;
using DDD.WalletShares;
using Microsoft.Extensions.Logging.Abstractions;
using NSubstitute;

namespace DDD.Application.Tests.Wallets;

public class CreditDuePushTests
{
    private readonly IWalletRepository _wallets = Substitute.For<IWalletRepository>();
    private readonly ITransactionRepository _transactions = Substitute.For<ITransactionRepository>();
    private readonly ICustomerDeviceRepository _devices = Substitute.For<ICustomerDeviceRepository>();
    private readonly IPushNotificationService _push = Substitute.For<IPushNotificationService>();
    private readonly ICustomerRepository _customers = Substitute.For<ICustomerRepository>();
    private readonly List<string> _sent = [];

    private readonly Wallet _card = new()
    {
        CustomerId = Guid.NewGuid(), Name = "Visa", WalletType = WalletType.Credit,
        CreditLimit = 20_000_000, PaymentDueDay = 10, InitialBalance = -2_000_000
    };

    public CreditDuePushTests()
    {
        _wallets.GetCreditWalletsWithDueDayAsync().Returns([_card]);
        _wallets.TryMarkCreditDueNotifiedAsync(default, default).ReturnsForAnyArgs(call =>
        {
            _card.CreditDueNotifiedFor = call.ArgAt<DateOnly>(1);
            return true;
        });
        Net(500_000);
        _devices.GetActiveByCustomerIdAsync(_card.CustomerId).Returns([new CustomerDevice { FcmToken = "t" }]);
        _push.WhenForAnyArgs(p => p.SendToDeviceTokensAsync(default!, default!, default!))
            .Do(call => _sent.Add($"{call.ArgAt<string>(1)}: {call.ArgAt<string>(2)}"));
    }

    private void Net(decimal net) => _transactions.GetNetAmountByWalletIdsAsync(default!, default!)
        .ReturnsForAnyArgs(new Dictionary<Guid, decimal> { [_card.Id] = net });

    /// <summary>Giờ Việt Nam.</summary>
    private Task At(int day, int hour = 9, int month = 12) => new PushDispatchService(
        Substitute.For<IReminderRepository>(), Substitute.For<IRecurringRuleRepository>(), _devices,
        Substitute.For<IWalletShareRepository>(), _customers,
        Substitute.For<IBudgetRepository>(), _transactions, _wallets, new WalletActivityQueue(), _push, Substitute.For<IAppNotificationRepository>(),
        NullLogger<PushDispatchService>.Instance)
        .NotifyCreditDueAsync(new DateTime(2026, month, day, hour, 0, 0, DateTimeKind.Utc).AddHours(-7));

    [Fact]
    public async Task Bao_truoc_nam_ngay_moi_ky_mot_lan_va_khong_bao_ban_dem()
    {
        await At(4);
        await At(5, hour: 0);
        Assert.Empty(_sent);

        await At(5);
        await At(6);
        await At(10);
        Assert.Equal(["Visa sắp tới hạn trả: Hạn trả 10/12/2026, đang nợ 1.500.000 đ."], _sent);

        _card.CreditDueNotifiedFor = new DateOnly(2026, 11, 10);
        await At(8);
        Assert.Equal(2, _sent.Count);
    }

    [Fact]
    public async Task Viet_bang_ngon_ngu_cua_nguoi_nhan()
    {
        _customers.GetLanguageAsync(_card.CustomerId).Returns("en");

        await At(5);
        Assert.Equal(["Visa payment due soon: Due Dec 10, 2026, you owe 1,500,000 đ."], _sent);
    }

    [Fact]
    public async Task Bao_theo_gio_cua_chu_the()
    {
        _card.Customer = new Customer { TimeZone = "America/New_York" };

        // 9 giờ sáng ngày 5 ở Việt Nam thì New York mới 21 giờ ngày 4.
        await At(5);
        Assert.Empty(_sent);

        await At(5, hour: 21);
        Assert.Single(_sent);
    }

    [Fact]
    public async Task Khong_no_thi_khong_bao_nhung_no_them_trong_nhung_ngay_do_thi_bao()
    {
        Net(2_000_000);
        await At(6);
        Assert.Empty(_sent);
        Assert.Null(_card.CreditDueNotifiedFor);

        Net(0);
        await At(8);
        Assert.Single(_sent);
    }
}
