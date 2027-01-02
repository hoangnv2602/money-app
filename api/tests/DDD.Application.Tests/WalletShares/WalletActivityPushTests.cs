using DDD.Abstractions.Infrastructure;
using DDD.Customers;
using DDD.Devices;
using DDD.Notifications;
using DDD.RecurringRules;
using DDD.Reminders;
using DDD.Wallets;
using DDD.WalletShares;
using Microsoft.Extensions.Logging.Abstractions;
using NSubstitute;
using NSubstitute.ExceptionExtensions;

namespace DDD.Application.Tests.WalletShares;

public class WalletActivityPushTests
{
    private readonly Customer _owner = new() { FullName = "Minh", Email = "minh@example.com", EmailVerified = true };
    private readonly Customer _lan = new() { FullName = "Lan", Email = "Lan@Example.com", EmailVerified = true };
    private readonly Customer _huy = new() { FullName = "Huy", Email = "huy@example.com", EmailVerified = true };
    private readonly Wallet _wallet;

    private readonly IWalletShareRepository _shares = Substitute.For<IWalletShareRepository>();
    private readonly ICustomerRepository _customers = Substitute.For<ICustomerRepository>();
    private readonly ICustomerDeviceRepository _devices = Substitute.For<ICustomerDeviceRepository>();
    private readonly IWalletRepository _wallets = Substitute.For<IWalletRepository>();
    private readonly WalletActivityQueue _queue = new();
    private readonly RecordingPush _push = new();

    public WalletActivityPushTests()
    {
        _wallet = new Wallet { CustomerId = _owner.Id, Customer = _owner, Name = "Gia đình", Currency = "VND" };
        foreach (var customer in new[] { _owner, _lan, _huy })
            _devices.GetActiveByCustomerIdAsync(customer.Id).Returns([new CustomerDevice { FcmToken = customer.FullName }]);
        _customers.GetNamesAsync(Arg.Any<IReadOnlyCollection<Guid>>()).Returns(new Dictionary<Guid, string>
        {
            [_owner.Id] = "Minh", [_lan.Id] = "Lan", [_huy.Id] = "Huy"
        });
        // Dựng trước: ShareOf cũng cấu hình _shares nên không lồng vào Returns được.
        WalletShare[] members = [ShareOf(_lan), ShareOf(_huy)];
        _shares.GetByWalletAsync(_wallet.Id).Returns(members);
    }

    private WalletShare ShareOf(Customer customer, bool accepted = true)
    {
        var share = new WalletShare
        {
            WalletId = _wallet.Id, Wallet = _wallet, InvitedEmail = WalletShare.NormalizeEmail(customer.Email),
            CustomerId = accepted ? customer.Id : null, Customer = accepted ? customer : null,
            AcceptedAt = accepted ? DateTime.UtcNow : null
        };
        _shares.GetByIdAsync(share.Id).Returns(share);
        return share;
    }

    private readonly IAppNotificationRepository _notices = Substitute.For<IAppNotificationRepository>();

    private Task FlushAsync() => new PushDispatchService(
        Substitute.For<IReminderRepository>(), Substitute.For<IRecurringRuleRepository>(), _devices,
        _shares, _customers, Substitute.For<DDD.Budgets.IBudgetRepository>(),
        Substitute.For<DDD.Transactions.ITransactionRepository>(), _wallets, _queue, _push, _notices, NullLogger<PushDispatchService>.Instance)
        .NotifyWalletActivityAsync();

    private void Act(
        WalletActivityKind kind, Guid? transaction = null, Customer? by = null,
        decimal? amount = -50000, string description = "Ăn trưa", Guid? wallet = null) =>
        _queue.Enqueue(new WalletActivity(
            wallet ?? _wallet.Id, (by ?? _lan).Id, transaction ?? Guid.NewGuid(), kind, amount, description));

    [Fact]
    public async Task Báo_cho_mọi_người_trong_ví_trừ_người_vừa_ghi()
    {
        Act(WalletActivityKind.Created);

        await FlushAsync();

        Assert.Equal(["Huy", "Minh"], _push.Sent.Select(s => s.Token).Order());
        Assert.All(_push.Sent, s =>
        {
            Assert.Equal("Gia đình", s.Title);
            Assert.Equal("Lan đã ghi -50.000 đ · Ăn trưa", s.Body);
            Assert.Equal("shared_wallet", s.Data["type"]);
            Assert.Equal(_wallet.Id.ToString(), s.Data["relatedId"]);
        });
    }

    [Fact]
    public async Task Nhiều_giao_dịch_liền_nhau_chỉ_thành_một_thông_báo_mỗi_người()
    {
        for (var i = 0; i < 30; i++) Act(WalletActivityKind.Created);
        await FlushAsync();
        Assert.Equal(2, _push.Sent.Count);
        Assert.Equal("Lan đã ghi 30 giao dịch", _push.Sent[0].Body);

        // Gửi rồi thì lượt sau không gửi lại.
        await FlushAsync();
        Assert.Equal(2, _push.Sent.Count);
    }

    [Fact]
    public async Task Vừa_ghi_vừa_xoá_giao_dịch_khác_nhau_thì_nói_gộp_là_thay_đổi()
    {
        Act(WalletActivityKind.Created);
        Act(WalletActivityKind.Deleted);

        await FlushAsync();

        Assert.Equal("Lan đã thay đổi 2 giao dịch", _push.Sent[0].Body);
    }

    [Fact]
    public async Task Ghi_xong_xoá_ngay_thì_không_báo_ghi_xong_sửa_thì_báo_số_mới()
    {
        var gone = Guid.NewGuid();
        Act(WalletActivityKind.Created, gone);
        Act(WalletActivityKind.Deleted, gone);
        await FlushAsync();
        Assert.Empty(_push.Sent);

        var edited = Guid.NewGuid();
        Act(WalletActivityKind.Created, edited);
        Act(WalletActivityKind.Updated, edited, amount: 1250000.5m, description: " ");
        await FlushAsync();
        Assert.Equal("Lan đã ghi +1.250.000,5 đ", _push.Sent[0].Body);
    }

    [Fact]
    public async Task Ví_không_chia_sẻ_hoặc_người_chưa_đồng_ý_thì_không_báo()
    {
        Act(WalletActivityKind.Created, by: _owner, wallet: Guid.NewGuid());
        WalletShare[] waiting = [ShareOf(_lan, accepted: false)];
        _shares.GetByWalletAsync(_wallet.Id).Returns(waiting);
        Act(WalletActivityKind.Created, by: _owner);

        await FlushAsync();

        Assert.Empty(_push.Sent);
    }

    [Fact]
    public async Task Một_ví_lỗi_không_làm_mất_thông_báo_của_ví_khác()
    {
        var broken = Guid.NewGuid();
        _shares.GetByWalletAsync(broken).ThrowsAsync(new InvalidOperationException());
        Act(WalletActivityKind.Created, wallet: broken);
        Act(WalletActivityKind.Deleted, amount: null);

        await FlushAsync();

        Assert.Equal("Lan đã xoá một khoản chuyển tiền", _push.Sent[0].Body);
    }

    [Fact]
    public async Task Lời_mời_chỉ_báo_cho_người_đã_xác_minh_email_và_đồng_ý_thì_báo_chủ_ví()
    {
        var pending = ShareOf(_lan, accepted: false);
        _queue.EnqueueShare(pending.Id);
        await FlushAsync();
        Assert.Empty(_push.Sent);

        _customers.GetVerifiedByEmailAsync("lan@example.com").Returns(_lan);
        _queue.EnqueueShare(pending.Id);
        await FlushAsync();
        var invited = Assert.Single(_push.Sent);
        Assert.Equal(("Lan", "Minh mời bạn dùng chung ví Gia đình"), (invited.Token, invited.Body));
        Assert.Equal("wallet_invitation", invited.Data["type"]);

        _queue.EnqueueShare(ShareOf(_lan).Id);
        await FlushAsync();
        Assert.Equal(("Minh", "Lan đã đồng ý dùng chung ví"), (_push.Sent[1].Token, _push.Sent[1].Body));
    }

    [Fact]
    public async Task Lời_mời_thu_hồi_trước_khi_gửi_thì_không_báo()
    {
        _queue.EnqueueShare(Guid.NewGuid());

        await FlushAsync();

        Assert.Empty(_push.Sent);
    }

    /// <summary>Minh có ba máy; máy "may-a" là máy vừa ghi.</summary>
    private Wallet ArrangeOwnDevices(string currency = "VND")
    {
        List<CustomerDevice> devices =
        [
            new() { DeviceId = "may-a", DeviceName = "Android", FcmToken = "A" },
            new() { DeviceId = "may-b", FcmToken = "B" },
            new() { DeviceId = "may-c", FcmToken = "C" }
        ];
        _devices.GetActiveByCustomerIdAsync(_owner.Id).Returns(devices);
        var wallet = new Wallet { CustomerId = _owner.Id, Name = "Ví", Currency = currency };
        _wallets.GetByIdAsync(wallet.Id).Returns(wallet);
        return wallet;
    }

    private void OwnAct(Wallet wallet, string? device, decimal amount = -50000, Guid? key = null, bool transfer = false) =>
        _queue.Enqueue(new WalletActivity(
            wallet.Id, _owner.Id, key ?? Guid.NewGuid(), WalletActivityKind.Created, amount, "Ăn trưa", device, transfer));

    [Fact]
    public async Task Ghi_ở_một_máy_thì_chỉ_các_máy_khác_của_mình_được_báo()
    {
        OwnAct(ArrangeOwnDevices(), "may-a");

        await FlushAsync();

        Assert.Equal(["B", "C"], _push.Sent.Select(s => s.Token));
        Assert.All(_push.Sent, s =>
        {
            Assert.Equal(("Cập nhật từ Android", "Bạn đã ghi -50.000 đ · Ăn trưa"), (s.Title, s.Body));
            Assert.Equal("own_activity", s.Data["type"]);
        });
    }

    [Fact]
    public async Task Chuyển_ví_chỉ_báo_một_lần_và_không_nói_là_thu_hay_chi()
    {
        var from = ArrangeOwnDevices();
        var to = ArrangeOwnDevices("USD");
        var key = Guid.NewGuid();
        OwnAct(from, "may-b", -250000, key, transfer: true);
        OwnAct(to, "may-b", 10, key, transfer: true);

        await FlushAsync();

        Assert.Equal(["A", "C"], _push.Sent.Select(s => s.Token));
        Assert.All(_push.Sent, s => Assert.Equal(
            ("Cập nhật từ máy khác", "Bạn đã ghi một khoản chuyển tiền"), (s.Title, s.Body)));
        await _notices.Received(1).AddAsync(Arg.Is<DDD.Notifications.AppNotification>(n =>
            n.Type == "own_activity" && n.ReadAt != null && n.Body == "Bạn đã ghi một khoản chuyển tiền"));
    }

    [Fact]
    public async Task Không_rõ_máy_nào_ghi_thì_không_báo_các_máy_của_mình()
    {
        OwnAct(ArrangeOwnDevices(), device: null);

        await FlushAsync();

        Assert.Empty(_push.Sent);
    }

    private sealed record Sent(string Token, string Title, string Body, IDictionary<string, string> Data);

    private sealed class RecordingPush : IPushNotificationService
    {
        public Task SendSignalAsync(IReadOnlyCollection<string> deviceTokens, string type) => Task.CompletedTask;

        public List<Sent> Sent { get; } = [];

        public Task SendToDeviceTokensAsync(
            IReadOnlyCollection<string> deviceTokens, string title, string body,
            IDictionary<string, string>? data = null, CancellationToken cancellationToken = default)
        {
            Sent.AddRange(deviceTokens.Select(t => new Sent(t, title, body, data!)));
            return Task.CompletedTask;
        }
    }
}
