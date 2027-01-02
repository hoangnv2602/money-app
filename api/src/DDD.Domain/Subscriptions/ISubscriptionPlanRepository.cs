namespace DDD.Subscriptions;

public interface ISubscriptionPlanRepository
{
    Task<SubscriptionPlan?> GetByIdAsync(Guid id);
    /// <summary>Null thì lấy mọi loại — dùng khi liệt kê toàn bộ gói cho quản trị.</summary>
    Task<IEnumerable<SubscriptionPlan>> GetAllAsync(string? category = null);
    /// <summary>Null thì lấy mọi loại — dùng khi liệt kê toàn bộ gói đang bán.</summary>
    Task<IEnumerable<SubscriptionPlan>> GetActiveAsync(string? category = null);
    Task<SubscriptionPlan?> GetByGooglePlayProductIdAsync(string productId);
    Task<SubscriptionPlan> AddAsync(SubscriptionPlan plan);
    Task UpdateAsync(SubscriptionPlan plan);
    Task DeleteAsync(Guid id);

    /// <summary>Đã có người mua hoặc đang đặt mua gói này.</summary>
    Task<bool> IsUsedAsync(Guid id);
}
