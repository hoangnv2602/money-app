namespace DDD.Dashboard;

/// <summary>
/// Read-model cho màn hình dashboard: toàn số liệu tổng hợp, không sửa dữ liệu.
/// Tách riêng khỏi repository của từng entity vì các câu này gộp nhiều bảng.
/// </summary>
public interface IDashboardRepository
{
    Task<int> CountCustomersAsync();
    Task<int> CountTransactionsAsync();
    Task<int> CountActiveSubscriptionsAsync(DateTime now);
    Task<decimal> SumSubscriptionRevenueAsync();
    Task<IReadOnlyList<RecentSubscriptionRow>> GetRecentSubscriptionsAsync(int take);
    Task<IReadOnlyList<TopCategoryRow>> GetTopCategoriesAsync(int take);
}

public record RecentSubscriptionRow(Guid Id, string CustomerName, string PlanName, string Status, DateTime StartDate, DateTime EndDate);

public record TopCategoryRow(Guid Id, string Name, string Icon, int TransactionCount);
