using DDD.Customers;
using DDD.EntityFrameworkCore;
using DDD.Subscriptions;
using Microsoft.EntityFrameworkCore;

namespace DDD.Dashboard;

public class DashboardRepository : IDashboardRepository
{
    private readonly AppDbContext _context;

    public DashboardRepository(AppDbContext context)
    {
        _context = context;
    }

    public Task<int> CountCustomersAsync() => _context.Customers.CountAsync();
    public Task<int> CountTransactionsAsync() => _context.Transactions.CountAsync();


    public Task<int> CountActiveSubscriptionsAsync(DateTime now) =>
        _context.Subscriptions.CountAsync(s => s.Status == "Active" && s.EndDate > now);

    public async Task<decimal> SumSubscriptionRevenueAsync() =>
        await _context.Subscriptions
            .Where(s => s.Status != "Cancelled")
            .SumAsync(s => (decimal?)s.Amount) ?? 0m;

    public async Task<IReadOnlyList<RecentSubscriptionRow>> GetRecentSubscriptionsAsync(int take) =>
        await _context.Subscriptions
            .OrderByDescending(s => s.CreatedAt)
            .Take(take)
            .Select(s => new RecentSubscriptionRow(
                s.Id,
                s.Customer != null ? s.Customer.FullName : string.Empty,
                s.SubscriptionPlan != null ? s.SubscriptionPlan.Name : string.Empty,
                s.Status,
                s.StartDate,
                s.EndDate))
            .ToListAsync();

    public async Task<IReadOnlyList<TopCategoryRow>> GetTopCategoriesAsync(int take) =>
        // Hai vế chuyển tiền không có danh mục nên bị loại luôn ở bộ lọc này.
        await _context.Transactions
            .Where(t => t.CategoryId != null)
            .GroupBy(t => t.CategoryId!.Value)
            .Select(g => new { CategoryId = g.Key, Count = g.Count() })
            .OrderByDescending(x => x.Count)
            .Take(take)
            .Join(_context.Categories,
                x => x.CategoryId,
                c => c.Id,
                (x, c) => new TopCategoryRow(c.Id, c.Name, c.Icon, x.Count))
            .ToListAsync();
}
