namespace DDD.Dashboard;

public class DashboardStatsDto
{
    public int TotalCustomers { get; set; }
    public decimal TotalRevenue { get; set; }
    public int TotalTransactions { get; set; }
    public int ActiveSubscriptions { get; set; }

    public List<RecentSubscriptionDto> RecentSubscriptions { get; set; } = [];
    public List<TopCategoryDto> TopCategories { get; set; } = [];
}
