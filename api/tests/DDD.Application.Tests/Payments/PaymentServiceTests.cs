using DDD.Abstractions;
using DDD.Abstractions.Infrastructure;
using DDD.AdminUsers;
using DDD.Auth;
using DDD.Common;
using DDD.Customers;
using DDD.Exceptions;
using DDD.Notifications;
using DDD.Payments;
using DDD.Subscriptions;
using DDD.Wallets;
using DDD.WalletShares;
using NSubstitute;

namespace DDD.Application.Tests.Payments;

public class PaymentServiceTests
{
    private readonly IPaymentRepository _payments = Substitute.For<IPaymentRepository>();
    private readonly ISubscriptionPlanRepository _plans = Substitute.For<ISubscriptionPlanRepository>();
    private readonly ISubscriptionRepository _subscriptions = Substitute.For<ISubscriptionRepository>();
    private readonly ICurrentUser _currentUser = Substitute.For<ICurrentUser>();

    private readonly INotificationService _notifications = Substitute.For<INotificationService>();

    private readonly IAdminRepository _admins = Substitute.For<IAdminRepository>();
    private readonly IEmailService _email = Substitute.For<IEmailService>();

    private readonly Guid _customerId = Guid.NewGuid();
    private readonly Guid _adminId = Guid.NewGuid();
    private readonly SubscriptionPlan _plan = new()
    {
        Id = Guid.NewGuid(), Name = "Premium năm", Price = 490_000m, DiscountedPrice = 390_000m, DurationDays = 365
    };

    public PaymentServiceTests()
    {
        _plans.GetByIdAsync(_plan.Id).Returns(_plan);
        _payments.GetBankAccountAsync().Returns(new BankAccount { IsEnabled = true, AccountNumber = "0000000000" });
        _payments.TryConfirmAsync(Arg.Any<Guid>(), Arg.Any<Subscription>(), Arg.Any<DateTime>(), Arg.Any<Guid?>())
            .Returns(true);
        _admins.GetEmailsWithPermissionAsync("payments.confirm").Returns(["a@example.com", "b@example.com"]);
    }

    private PaymentService CreateService() => new(
        _payments, _plans, _subscriptions,
        new ResourceGuard(_currentUser, Substitute.For<IWalletRepository>(), Substitute.For<IWalletShareRepository>()),
        _currentUser, _notifications, _admins, _email,
        new AuthOptions { ResetPasswordUrl = "https://admin.example.com/reset-password" });

    private void SignedInAsAdmin()
    {
        _currentUser.IsAdmin.Returns(true);
        _currentUser.UserId.Returns(_adminId);
    }

    private TransferOrder ExistingOrder(TransferOrderStatus status, decimal amount = 390_000m, Guid? planId = null)
    {
        var order = new TransferOrder
        {
            CustomerId = _customerId, SubscriptionPlanId = planId ?? _plan.Id, SubscriptionPlan = _plan,
            Code = "GOICU", Amount = amount, Status = status
        };
        _payments.GetLatestOrderAsync(_customerId).Returns(order);
        _payments.GetOrderAsync(order.Id).Returns(order);
        return order;
    }

    private Task<TransferOrderDto> Create() =>
        CreateService().CreateOrderAsync(_customerId, new CreateTransferOrderRequest { SubscriptionPlanId = _plan.Id });

    [Fact]
    public async Task So_tien_lay_gia_khuyen_mai_cua_goi_va_co_ma_rieng()
    {
        var first = await Create();
        var second = await Create();

        Assert.Equal(390_000m, first.Amount);
        Assert.Matches("^GOI[A-Z2-9]{8}$", first.Code);
        Assert.NotEqual(first.Code, second.Code);
    }

    [Fact]
    public async Task Mo_lai_dung_goi_do_thi_giu_nguyen_ma_cu()
    {
        ExistingOrder(TransferOrderStatus.Pending);

        Assert.Equal("GOICU", (await Create()).Code);
        await _payments.DidNotReceive().AddOrderAsync(Arg.Any<TransferOrder>());
    }

    [Fact]
    public async Task Doi_goi_hoac_goi_doi_gia_thi_huy_don_cu_va_tao_don_moi()
    {
        var old = ExistingOrder(TransferOrderStatus.Pending, amount: 1m);

        Assert.NotEqual("GOICU", (await Create()).Code);
        await _payments.Received(1).TryMoveAsync(
            old.Id, Arg.Any<TransferOrderStatus[]>(), TransferOrderStatus.Cancelled, Arg.Any<DateTime>());
    }

    [Fact]
    public async Task Dang_cho_xac_nhan_thi_khong_tao_them_don()
    {
        ExistingOrder(TransferOrderStatus.Reported);
        await Assert.ThrowsAsync<InvalidOperationException>(Create);
    }

    [Theory]
    [InlineData(TransferOrderStatus.Pending, "970436", true)]
    [InlineData(TransferOrderStatus.Pending, null, false)]
    [InlineData(TransferOrderStatus.Reported, "970436", false)]
    public async Task Chi_don_chua_chuyen_tien_moi_co_ma_qr(TransferOrderStatus status, string? bankBin, bool hasQr)
    {
        _payments.GetBankAccountAsync().Returns(
            new BankAccount { IsEnabled = true, AccountNumber = "0000000000", BankBin = bankBin });
        ExistingOrder(status);

        Assert.Equal(hasQr, (await CreateService().GetTransferInfoAsync(_customerId)).QrContent != null);
    }

    [Theory]
    [InlineData(false, SubscriptionPlanCategories.App)]
    [InlineData(true, SubscriptionPlanCategories.BankLinking)]
    public async Task Goi_da_tat_hoac_goi_lien_ket_ngan_hang_thi_khong_ban(bool active, string category)
    {
        _plan.IsActive = active;
        _plan.Category = category;
        await Assert.ThrowsAsync<InvalidOperationException>(Create);
    }

    [Fact]
    public async Task Chua_bat_chuyen_khoan_thi_khong_lo_so_tai_khoan_va_khong_tao_don()
    {
        _payments.GetBankAccountAsync().Returns(new BankAccount { IsEnabled = false, AccountNumber = "0000000000" });

        Assert.Null((await CreateService().GetTransferInfoAsync(_customerId)).BankAccount);
        await Assert.ThrowsAsync<InvalidOperationException>(Create);
    }

    [Fact]
    public async Task Khong_bao_da_chuyen_ho_don_cua_nguoi_khac()
    {
        var order = ExistingOrder(TransferOrderStatus.Pending);
        await Assert.ThrowsAsync<KeyNotFoundException>(
            () => CreateService().ReportTransferredAsync(Guid.NewGuid(), order.Id));
    }

    [Theory]
    [InlineData(true, 1)]
    [InlineData(false, 0)]
    public async Task Bao_quan_tri_mot_lan_du_khach_bam_nhieu_lan(bool moved, int times)
    {
        var order = ExistingOrder(TransferOrderStatus.Pending);
        _payments.TryMoveAsync(order.Id, Arg.Any<TransferOrderStatus[]>(), TransferOrderStatus.Reported, Arg.Any<DateTime>())
            .Returns(moved);

        await CreateService().ReportTransferredAsync(_customerId, order.Id);

        await _notifications.Received(times).NotifyTransferReportedAsync();
        await _email.Received(times * 2).SendTransferReportedEmailAsync(
            Arg.Any<string>(),
            Arg.Is<TransferReportedEmail>(e => e.Code == "GOICU" && e.ReviewUrl == "https://admin.example.com/payments"));
    }

    [Fact]
    public async Task Khach_khong_tu_xac_nhan_hay_doi_tai_khoan_nhan_tien_duoc()
    {
        var order = ExistingOrder(TransferOrderStatus.Reported);
        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().ConfirmAsync(order.Id));
        await Assert.ThrowsAsync<ForbiddenAccessException>(
            () => CreateService().UpdateBankAccountAsync(new UpdateBankAccountRequest()));
    }

    [Fact]
    public async Task Xac_nhan_khi_goi_cu_con_han_thi_cong_noi_tiep()
    {
        SignedInAsAdmin();
        var order = ExistingOrder(TransferOrderStatus.Reported);
        var end = DateTime.UtcNow.AddDays(10);
        _subscriptions.GetActiveByCustomerIdAsync(_customerId, SubscriptionPlanCategories.App)
            .Returns(new Subscription { EndDate = end });

        await CreateService().ConfirmAsync(order.Id);

        await _payments.Received(1).TryConfirmAsync(order.Id, Arg.Is<Subscription>(s =>
            s.CustomerId == _customerId && s.EndDate == end.AddDays(365) && s.Amount == 390_000m &&
            s.PaymentMethod == PaymentMethods.BankTransfer && s.PaymentId == "GOICU"), Arg.Any<DateTime>(), _adminId);
    }

    [Fact]
    public async Task Xac_nhan_lan_hai_thi_bao_loi()
    {
        SignedInAsAdmin();
        var order = ExistingOrder(TransferOrderStatus.Paid);
        _payments.TryConfirmAsync(order.Id, Arg.Any<Subscription>(), Arg.Any<DateTime>(), Arg.Any<Guid?>()).Returns(false);

        await Assert.ThrowsAsync<InvalidOperationException>(() => CreateService().ConfirmAsync(order.Id));
        await _email.DidNotReceiveWithAnyArgs().SendPlanActivatedEmailAsync(default!, default!);
    }

    [Fact]
    public async Task Xac_nhan_xong_thi_bao_khach_kem_ngay_het_han_moi()
    {
        SignedInAsAdmin();
        var order = ExistingOrder(TransferOrderStatus.Reported);
        order.Customer = new Customer { Email = "khach@example.com" };
        var currentEnd = DateTime.UtcNow.AddDays(10);
        _subscriptions.GetActiveByCustomerIdAsync(_customerId, _plan.Category).Returns(new Subscription { EndDate = currentEnd });

        await CreateService().ConfirmAsync(order.Id);

        await _email.Received(1).SendPlanActivatedEmailAsync(
            "khach@example.com", Arg.Is<PlanActivatedEmail>(e => e.EndDate == DayZone.Vietnam.Today(currentEnd.AddDays(365)) && e.Amount == 390_000m));
    }

    [Theory]
    [InlineData("12-34")]
    [InlineData("123")]
    [InlineData("")]
    public async Task So_tai_khoan_sai_dang_thi_tu_choi(string number)
    {
        SignedInAsAdmin();
        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().UpdateBankAccountAsync(
            new UpdateBankAccountRequest { BankName = "NH", AccountName = "CTY", AccountNumber = number }));
    }
}
