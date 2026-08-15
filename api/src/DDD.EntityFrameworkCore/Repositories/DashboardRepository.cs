using DDD.Domain.Interfaces.Repositories;
using Microsoft.EntityFrameworkCore;

namespace DDD.EntityFrameworkCore.Repositories;

public class DashboardRepository : IDashboardRepository
{
    private readonly AppDbContext _context;

    public DashboardRepository(AppDbContext context)
    {
        _context = context;
    }

    public Task<int> CountCustomersAsync() => _context.Customers.CountAsync();

    public Task<int> CountBooksAsync() => _context.Books.CountAsync();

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
                s.StartDate))
            .ToListAsync();

    public async Task<IReadOnlyList<TopCategoryRow>> GetTopCategoriesAsync(int take) =>
        await _context.BookTransactions
            .GroupBy(t => t.CategoryId)
            .Select(g => new { CategoryId = g.Key, Count = g.Count() })
            .OrderByDescending(x => x.Count)
            .Take(take)
            .Join(_context.Categories,
                x => x.CategoryId,
                c => c.Id,
                (x, c) => new TopCategoryRow(c.Id, c.Name, x.Count))
            .ToListAsync();
}
