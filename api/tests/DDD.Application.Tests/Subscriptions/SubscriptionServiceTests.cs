using DDD.Abstractions;
using DDD.Common;
using DDD.Exceptions;
using DDD.Subscriptions;
using DDD.Wallets;
using NSubstitute;

namespace DDD.Application.Tests.Subscriptions;

/// <summary>
/// Gói "App" và gói "BankLinking" phải độc lập nhau — có gói này không được coi là có gói
/// kia. Và <see cref="ISubscriptionRepository.GetActiveByCustomerIdAsync"/> chỉ lọc theo
/// Status, nên tầng service phải tự loại gói đã hết hạn.
/// </summary>
public class SubscriptionServiceTests
{
    private readonly ISubscriptionPlanRepository _plans = Substitute.For<ISubscriptionPlanRepository>();
    private readonly ISubscriptionRepository _subscriptions = Substitute.For<ISubscriptionRepository>();
    private readonly ICurrentUser _currentUser = Substitute.For<ICurrentUser>();
    private readonly IWalletRepository _wallets = Substitute.For<IWalletRepository>();

    private readonly DDD.Abstractions.Infrastructure.GooglePlayOptions _googlePlay = new();

    private readonly Guid _customerId = Guid.NewGuid();

    public SubscriptionServiceTests()
    {
        _currentUser.CustomerId.Returns(_customerId);
        _currentUser.IsAdmin.Returns(false);
    }

    private SubscriptionService CreateService() => new(
        _plans, _subscriptions, new ResourceGuard(_currentUser, _wallets, Substitute.For<DDD.WalletShares.IWalletShareRepository>()),
        _googlePlay);

    private Subscription ActiveSubscription(int endsInDays = 30) => new()
    {
        CustomerId = _customerId,
        EndDate = DateTime.UtcNow.AddDays(endsInDays),
        SubscriptionPlan = new SubscriptionPlan { Category = SubscriptionPlanCategories.App }
    };

    [Fact]
    public async Task Co_goi_App_khong_coi_la_co_goi_BankLinking()
    {
        _subscriptions.GetActiveByCustomerIdAsync(_customerId, SubscriptionPlanCategories.App)
            .Returns(ActiveSubscription());
        _subscriptions.GetActiveByCustomerIdAsync(_customerId, SubscriptionPlanCategories.BankLinking)
            .Returns((Subscription?)null);

        var service = CreateService();

        var appSubscription = await service.GetActiveSubscriptionAsync(_customerId, SubscriptionPlanCategories.App);
        var bankSubscription = await service.GetActiveSubscriptionAsync(_customerId, SubscriptionPlanCategories.BankLinking);

        Assert.NotNull(appSubscription);
        Assert.Null(bankSubscription);
    }

    [Fact]
    public async Task Goi_da_het_han_khong_duoc_tinh_la_dang_hoat_dong()
    {
        _subscriptions.GetActiveByCustomerIdAsync(_customerId, SubscriptionPlanCategories.App)
            .Returns(ActiveSubscription(endsInDays: -1));

        var service = CreateService();

        var result = await service.GetActiveSubscriptionAsync(_customerId, SubscriptionPlanCategories.App);

        Assert.Null(result);
    }

    [Fact]
    public async Task Chua_dang_ky_goi_nao_thi_tra_ve_null()
    {
        _subscriptions.GetActiveByCustomerIdAsync(_customerId, Arg.Any<string>())
            .Returns((Subscription?)null);

        var service = CreateService();

        var result = await service.GetActiveSubscriptionAsync(_customerId, SubscriptionPlanCategories.BankLinking);

        Assert.Null(result);
    }

    [Fact]
    public async Task Khach_khong_tu_cap_goi_cho_minh_duoc()
    {
        var plan = new SubscriptionPlan { Id = Guid.NewGuid(), DurationDays = 30, Price = 49000 };
        _plans.GetByIdAsync(plan.Id).Returns(plan);
        var service = CreateService();

        await Assert.ThrowsAsync<InvalidOperationException>(() => service.SubscribeAsync(
            _customerId, new SubscribeRequest { SubscriptionPlanId = plan.Id, PaymentId = "bia-dat" }));
        await Assert.ThrowsAsync<ForbiddenAccessException>(() => service.CreateSubscriptionAsync(
            new CreateSubscriptionRequest { CustomerId = _customerId, SubscriptionPlanId = plan.Id }));

        await _subscriptions.DidNotReceive().AddAsync(Arg.Any<Subscription>());
    }

    [Fact]
    public async Task Admin_van_cap_goi_cho_khach_duoc()
    {
        _currentUser.IsAdmin.Returns(true);
        var plan = new SubscriptionPlan { Id = Guid.NewGuid(), DurationDays = 30, Price = 49000 };
        _plans.GetByIdAsync(plan.Id).Returns(plan);

        await CreateService().CreateSubscriptionAsync(
            new CreateSubscriptionRequest { CustomerId = _customerId, SubscriptionPlanId = plan.Id });

        await _subscriptions.Received(1).AddAsync(Arg.Is<Subscription>(s => s.CustomerId == _customerId));
    }

    [Theory]
    [InlineData(null, 390000)]
    [InlineData(0, null)]
    [InlineData(300000, 300000)]
    public async Task Sua_goi_null_giu_khuyen_mai_con_0_thi_bo(int? sent, int? expected)
    {
        _currentUser.IsAdmin.Returns(true);
        var plan = new SubscriptionPlan { Id = Guid.NewGuid(), DurationDays = 365, Price = 490_000, DiscountedPrice = 390_000, MaxDevices = 5 };
        _plans.GetByIdAsync(plan.Id).Returns(plan);

        var result = await CreateService().UpdatePlanAsync(plan.Id, new UpdateSubscriptionPlanRequest { DiscountedPrice = sent });

        Assert.Equal((decimal?)expected, result.DiscountedPrice);
    }

    [Theory]
    [InlineData(300000, null, null)]
    [InlineData(null, 490000, null)]
    [InlineData(null, -1, null)]
    [InlineData(null, null, 0)]
    public async Task Sua_goi_ra_gia_hoac_so_thiet_bi_vo_ly_thi_tu_choi(int? price, int? sale, int? devices)
    {
        _currentUser.IsAdmin.Returns(true);
        var plan = new SubscriptionPlan { Id = Guid.NewGuid(), DurationDays = 365, Price = 490_000, DiscountedPrice = 390_000, MaxDevices = 5 };
        _plans.GetByIdAsync(plan.Id).Returns(plan);

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().UpdatePlanAsync(plan.Id,
            new UpdateSubscriptionPlanRequest { Price = price, DiscountedPrice = sale, MaxDevices = devices }));
        await _plans.DidNotReceive().UpdateAsync(Arg.Any<SubscriptionPlan>());
    }

    [Fact]
    public async Task Goi_da_co_nguoi_mua_thi_khong_xoa_duoc()
    {
        _currentUser.IsAdmin.Returns(true);
        var id = Guid.NewGuid();
        _plans.IsUsedAsync(id).Returns(true);

        await Assert.ThrowsAsync<InvalidOperationException>(() => CreateService().DeletePlanAsync(id));
        await _plans.DidNotReceive().DeleteAsync(id);
    }

    [Theory]
    [InlineData("", null)]
    [InlineData("{}", "premium_monthly")]
    public async Task Server_chua_kiem_duoc_hoa_don_thi_app_khong_duoc_moi_mua(string serviceAccount, string? expected)
    {
        _googlePlay.ServiceAccountJson = serviceAccount;
        _plans.GetActiveAsync(null).Returns([new SubscriptionPlan { GooglePlayProductId = "premium_monthly" }]);

        Assert.Equal(expected, (await CreateService().GetActivePlansAsync()).Single().GooglePlayProductId);
    }

    [Fact]
    public async Task Goi_mua_qua_Google_Play_khong_huy_duoc_o_server()
    {
        var subscription = ActiveSubscription();
        subscription.PaymentMethod = DDD.Payments.PaymentMethods.GooglePlay;
        _subscriptions.GetByIdAsync(subscription.Id).Returns(subscription);

        await Assert.ThrowsAsync<InvalidOperationException>(() => CreateService().CancelSubscriptionAsync(subscription.Id));
        Assert.Equal("Active", subscription.Status);
    }

    [Theory]
    [InlineData("Premium Monthly")]
    [InlineData("premium_monthly")]
    public async Task Ma_Google_Play_sai_dang_hoac_dang_dung_cho_goi_khac_thi_khong_luu(string productId)
    {
        _currentUser.IsAdmin.Returns(true);
        _plans.GetByGooglePlayProductIdAsync("premium_monthly").Returns(new SubscriptionPlan { Name = "Khác" });

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreatePlanAsync(
            new CreateSubscriptionPlanRequest { Name = "x", Price = 1, GooglePlayProductId = productId }));
    }
}
