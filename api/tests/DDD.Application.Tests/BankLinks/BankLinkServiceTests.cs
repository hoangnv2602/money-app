using DDD.Abstractions;
using DDD.Abstractions.Infrastructure;
using DDD.BankLinks;
using DDD.Common;
using DDD.Devices;
using DDD.Exceptions;
using DDD.Subscriptions;
using DDD.Wallets;
using DDD.WalletShares;
using NSubstitute;

namespace DDD.Application.Tests.BankLinks;

public class BankLinkServiceTests
{
    private static readonly Guid Me = Guid.NewGuid();

    private readonly IBankLinkRepository _links = Substitute.For<IBankLinkRepository>();
    private readonly IWalletRepository _wallets = Substitute.For<IWalletRepository>();
    private readonly IPlanLimitService _plan = Substitute.For<IPlanLimitService>();
    private readonly ICurrentUser _user = Substitute.For<ICurrentUser>();
    private readonly ICustomerDeviceRepository _devices = Substitute.For<ICustomerDeviceRepository>();
    private readonly IPushNotificationService _push = Substitute.For<IPushNotificationService>();
    private readonly Wallet _wallet = new() { Id = Guid.NewGuid(), CustomerId = Me, Name = "Vietcombank", Currency = "VND" };
    private readonly List<BankTransaction> _received = [];

    public BankLinkServiceTests()
    {
        _user.IsAuthenticated.Returns(true);
        _user.CustomerId.Returns(Me);
        _wallets.GetByIdAsync(_wallet.Id).Returns(_wallet);
        _plan.GetAsync(Me).Returns(new PlanLimitsDto { IsPremium = true });
        _devices.GetActiveByCustomerIdAsync(Me).Returns([]);
        _links.When(l => l.AddAsync(Arg.Any<BankLink>())).Do(call =>
        {
            var link = call.Arg<BankLink>();
            _links.GetByWalletIdAsync(_wallet.Id).Returns(link);
            _links.GetByKeyHashAsync(Arg.Any<string>()).Returns(c => c.Arg<string>() == link.KeyHash ? link : null);
        });
        _links.AddTransactionAsync(Arg.Any<BankLink>(), Arg.Do<BankTransaction>(_received.Add)).Returns(true);
    }

    private BankLinkService Service() =>
        new(_links, _wallets, _plan, new ResourceGuard(_user, _wallets, Substitute.For<IWalletShareRepository>()), _devices, _push);

    private static SepayWebhookRequest Hook(string type = "out", decimal amount = 85000) => new()
    {
        Id = 92704, Gateway = "Vietcombank", TransactionDate = "2026-12-31 00:30:00", Content = "MUA CA PHE",
        TransferType = type, TransferAmount = amount
    };

    [Fact]
    public async Task Receives_a_transaction_signed_with_the_current_key()
    {
        var key = (await Service().ConnectAsync(_wallet.Id)).Key;
        await Service().ReceiveInternalAsync($"Apikey {key}", Hook());

        var transaction = Assert.Single(_received);
        Assert.False(transaction.IsIncome);
        Assert.Equal(85000, transaction.Amount);
        Assert.Equal("92704", transaction.ExternalId);
        Assert.Equal(new DateTime(2026, 12, 30, 17, 30, 0, DateTimeKind.Utc), transaction.OccurredAt);
    }

    [Fact]
    public async Task Signals_the_owners_devices_once_per_new_transaction()
    {
        _devices.GetActiveByCustomerIdAsync(Me).Returns([
            new CustomerDevice { CustomerId = Me, DeviceId = "a", FcmToken = "token-a" },
            new CustomerDevice { CustomerId = Me, DeviceId = "web" }
        ]);
        var key = (await Service().ConnectAsync(_wallet.Id)).Key;

        await Service().ReceiveInternalAsync($"Apikey {key}", Hook());
        // SePay gửi lại đúng khoản đó.
        _links.AddTransactionAsync(Arg.Any<BankLink>(), Arg.Any<BankTransaction>()).Returns(false);
        await Service().ReceiveInternalAsync($"Apikey {key}", Hook());

        await _push.Received(1).SendSignalAsync(
            Arg.Is<IReadOnlyCollection<string>>(t => t.SequenceEqual(new[] { "token-a" })), "bank_transaction");
    }

    [Fact]
    public async Task Rejects_missing_wrong_and_replaced_keys()
    {
        var old = (await Service().ConnectAsync(_wallet.Id)).Key;
        var current = (await Service().ConnectAsync(_wallet.Id)).Key;
        Assert.NotEqual(old, current);

        foreach (var header in new[] { null, "", "Apikey ", "Apikey sai", $"Bearer {current}", $"Apikey {old}" })
            await Assert.ThrowsAsync<UnauthorizedAccessException>(() => Service().ReceiveInternalAsync(header, Hook()));
        Assert.Empty(_received);

        await Service().ReceiveInternalAsync($"Apikey {current}", Hook());
        Assert.Single(_received);
    }

    [Fact]
    public async Task Rejects_amounts_and_directions_it_does_not_understand()
    {
        var key = (await Service().ConnectAsync(_wallet.Id)).Key;

        await Assert.ThrowsAsync<ArgumentException>(() => Service().ReceiveInternalAsync($"Apikey {key}", Hook(amount: -1)));
        await Assert.ThrowsAsync<ArgumentException>(() => Service().ReceiveInternalAsync($"Apikey {key}", Hook("khac")));
        Assert.Empty(_received);
    }

    [Fact]
    public async Task Connecting_needs_premium_a_vnd_wallet_and_ownership()
    {
        _plan.GetAsync(Me).Returns(new PlanLimitsDto { IsPremium = false });
        await Assert.ThrowsAsync<PlanLimitReachedException>(() => Service().ConnectAsync(_wallet.Id));

        _wallet.Currency = "USD";
        await Assert.ThrowsAsync<ArgumentException>(() => Service().ConnectAsync(_wallet.Id));

        _wallet.CustomerId = Guid.NewGuid();
        await Assert.ThrowsAsync<ForbiddenAccessException>(() => Service().ConnectAsync(_wallet.Id));
    }

    [Fact]
    public async Task Cannot_handle_a_transaction_of_someone_elses_wallet()
    {
        _wallet.CustomerId = Guid.NewGuid();
        var transaction = new BankTransaction { BankLink = new BankLink { WalletId = _wallet.Id } };
        _links.GetTransactionAsync(transaction.Id).Returns(transaction);

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => Service().MarkHandledAsync(transaction.Id));
        await _links.DidNotReceiveWithAnyArgs().MarkHandledAsync(default);
    }
}
