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

    private readonly Guid _customerId = Guid.NewGuid();

    public SubscriptionServiceTests()
    {
        _currentUser.CustomerId.Returns(_customerId);
        _currentUser.IsAdmin.Returns(false);
    }

    private SubscriptionService CreateService() => new(
        _plans, _subscriptions, new ResourceGuard(_currentUser, _wallets, Substitute.For<DDD.WalletShares.IWalletShareRepository>()));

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
}
