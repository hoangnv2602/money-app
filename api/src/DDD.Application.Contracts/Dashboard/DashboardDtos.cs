namespace DDD.Application.Contracts.Dashboard;

public class DashboardStatsDto
{
    public int TotalCustomers { get; set; }
    public decimal TotalRevenue { get; set; }
    public int TotalTransactions { get; set; }
    public int ActiveSubscriptions { get; set; }

    public List<RecentSubscriptionDto> RecentSubscriptions { get; set; } = [];
    public List<TopCategoryDto> TopCategories { get; set; } = [];
}

public class RecentSubscriptionDto
{
    public Guid Id { get; set; }
    public string CustomerName { get; set; } = string.Empty;
    public string PlanName { get; set; } = string.Empty;
    public string Status { get; set; } = string.Empty;
    public DateTime StartDate { get; set; }
}

public class TopCategoryDto
{
    public Guid Id { get; set; }
    public string Name { get; set; } = string.Empty;

    /// <summary>Số giao dịch thuộc danh mục này. Category gắn với giao dịch, không gắn với sổ.</summary>
    public int TransactionCount { get; set; }
}
