using DDD.Application.Common;
using DDD.Application.Contracts.Abstractions;
using DDD.Application.Contracts.Exceptions;
using DDD.Application.Dashboard;
using DDD.Domain.Interfaces.Repositories;
using NSubstitute;

namespace DDD.Application.Tests.Dashboard;

public class DashboardServiceTests
{
    private readonly IDashboardRepository _dashboard = Substitute.For<IDashboardRepository>();
    private readonly IBookRepository _books = Substitute.For<IBookRepository>();
    private readonly IWalletRepository _wallets = Substitute.For<IWalletRepository>();
    private readonly ICurrentUser _currentUser = Substitute.For<ICurrentUser>();

    private DashboardService CreateService() =>
        new(_dashboard, new ResourceGuard(_currentUser, _books, _wallets));

    private void SignedInAsAdmin()
    {
        _currentUser.IsAuthenticated.Returns(true);
        _currentUser.IsAdmin.Returns(true);
        _currentUser.CustomerId.Returns((Guid?)null);
    }

    [Fact]
    public async Task Stats_are_admin_only()
    {
        _currentUser.IsAuthenticated.Returns(true);
        _currentUser.IsAdmin.Returns(false);
        _currentUser.CustomerId.Returns(Guid.NewGuid());

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().GetStatsAsync());

        await _dashboard.DidNotReceive().CountCustomersAsync();
    }

    [Fact]
    public async Task Stats_map_every_number_from_the_repository()
    {
        SignedInAsAdmin();
        _dashboard.CountCustomersAsync().Returns(42);
        _dashboard.CountBooksAsync().Returns(7);
        _dashboard.CountActiveSubscriptionsAsync(Arg.Any<DateTime>()).Returns(3);
        _dashboard.SumSubscriptionRevenueAsync().Returns(1_500_000m);

        var stats = await CreateService().GetStatsAsync();

        Assert.Equal(42, stats.TotalCustomers);
        Assert.Equal(7, stats.TotalBooks);
        Assert.Equal(3, stats.ActiveSubscriptions);
        Assert.Equal(1_500_000m, stats.TotalRevenue);
    }

    [Fact]
    public async Task Recent_subscriptions_and_top_categories_are_mapped()
    {
        SignedInAsAdmin();
        var subscriptionId = Guid.NewGuid();
        var categoryId = Guid.NewGuid();
        var startDate = new DateTime(2026, 8, 1, 0, 0, 0, DateTimeKind.Utc);

        _dashboard.GetRecentSubscriptionsAsync(Arg.Any<int>()).Returns(new[]
        {
            new RecentSubscriptionRow(subscriptionId, "Nguyễn Văn A", "Premium Monthly", "Active", startDate)
        });
        _dashboard.GetTopCategoriesAsync(Arg.Any<int>()).Returns(new[]
        {
            new TopCategoryRow(categoryId, "Ăn uống", 12)
        });

        var stats = await CreateService().GetStatsAsync();

        var subscription = Assert.Single(stats.RecentSubscriptions);
        Assert.Equal(subscriptionId, subscription.Id);
        Assert.Equal("Nguyễn Văn A", subscription.CustomerName);
        Assert.Equal("Premium Monthly", subscription.PlanName);
        Assert.Equal(startDate, subscription.StartDate);

        var category = Assert.Single(stats.TopCategories);
        Assert.Equal(categoryId, category.Id);
        Assert.Equal("Ăn uống", category.Name);
        Assert.Equal(12, category.TransactionCount);
    }

    [Fact]
    public async Task Active_subscriptions_are_counted_against_the_current_time()
    {
        SignedInAsAdmin();
        var before = DateTime.UtcNow;

        await CreateService().GetStatsAsync();

        await _dashboard.Received(1).CountActiveSubscriptionsAsync(
            Arg.Is<DateTime>(now => now >= before && now <= DateTime.UtcNow));
    }
}
