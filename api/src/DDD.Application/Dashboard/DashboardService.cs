using DDD.Common;

namespace DDD.Dashboard;

/// <summary>Số liệu tổng hợp toàn hệ thống — chỉ admin được xem.</summary>
public class DashboardService : IDashboardService
{
    private const int RecentSubscriptionCount = 5;
    private const int TopCategoryCount = 5;

    private readonly IDashboardRepository _dashboardRepository;
    private readonly ResourceGuard _guard;

    public DashboardService(IDashboardRepository dashboardRepository, ResourceGuard guard)
    {
        _dashboardRepository = dashboardRepository;
        _guard = guard;
    }

    public async Task<DashboardStatsDto> GetStatsAsync()
    {
        _guard.EnsureAdmin();

        var now = DateTime.UtcNow;

        var totalCustomers = await _dashboardRepository.CountCustomersAsync();
        var totalTransactions = await _dashboardRepository.CountTransactionsAsync();
        var activeSubscriptions = await _dashboardRepository.CountActiveSubscriptionsAsync(now);
        var totalRevenue = await _dashboardRepository.SumSubscriptionRevenueAsync();
        var recentSubscriptions = await _dashboardRepository.GetRecentSubscriptionsAsync(RecentSubscriptionCount);
        var topCategories = await _dashboardRepository.GetTopCategoriesAsync(TopCategoryCount);

        return new DashboardStatsDto
        {
            TotalCustomers = totalCustomers,
            TotalTransactions = totalTransactions,
            ActiveSubscriptions = activeSubscriptions,
            TotalRevenue = totalRevenue,
            RecentSubscriptions = recentSubscriptions
                .Select(s => new RecentSubscriptionDto
                {
                    Id = s.Id,
                    CustomerName = s.CustomerName,
                    PlanName = s.PlanName,
                    // Không có job nào đổi trạng thái khi hết hạn, cột này đứng mãi ở "Active".
                    Status = s.Status == "Active" && s.EndDate <= now ? "Expired" : s.Status,
                    StartDate = s.StartDate
                })
                .ToList(),
            TopCategories = topCategories
                .Select(c => new TopCategoryDto
                {
                    Id = c.Id,
                    Name = c.Name,
                    Icon = c.Icon,
                    TransactionCount = c.TransactionCount
                })
                .ToList()
        };
    }
}
