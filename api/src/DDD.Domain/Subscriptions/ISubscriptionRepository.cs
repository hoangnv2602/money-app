namespace DDD.Subscriptions;

public interface ISubscriptionRepository
{
    Task<Subscription?> GetByIdAsync(Guid id);
    Task<Subscription?> GetByCustomerIdAsync(Guid customerId);
    /// <summary>
    /// Gói có <c>Status == "Active"</c> của khách hàng trong một loại gói (<see
    /// cref="SubscriptionPlanCategories"/>) — mỗi loại xét độc lập, nên phải truyền rõ
    /// muốn xem loại nào (một khách hàng có thể có cả gói "App" lẫn "BankLinking" cùng
    /// lúc). Chỉ lọc theo <c>Status</c>, KHÔNG tự loại gói đã hết hạn: trạng thái không
    /// tự chuyển "Expired" theo thời gian. Chỗ gọi phải tự kiểm thêm
    /// <c>EndDate >= DateTime.UtcNow</c> — xem cách <c>CustomerDeviceService</c> làm.
    /// </summary>
    Task<Subscription?> GetActiveByCustomerIdAsync(Guid customerId, string category);
    Task<IEnumerable<Subscription>> GetAllAsync();
    Task<Subscription> AddAsync(Subscription subscription);
    Task UpdateAsync(Subscription subscription);
    Task DeleteAsync(Guid id);
}
