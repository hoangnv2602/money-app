namespace DDD.Subscriptions;

public interface ISubscriptionService
{
    /// <summary>Null thì lấy mọi loại gói.</summary>
    Task<List<SubscriptionPlanDto>> GetAllPlansAsync(string? category = null);

    /// <summary>Null thì lấy mọi loại gói.</summary>
    Task<List<SubscriptionPlanDto>> GetActivePlansAsync(string? category = null);
    Task<SubscriptionPlanDto?> GetPlanByIdAsync(Guid id);

    /// <summary>
    /// Gói "App"/"BankLinking" (<see cref="SubscriptionPlanCategories"/>) đang hiệu lực
    /// của khách hàng — hai loại độc lập nhau nên phải hỏi rõ loại nào, mặc định "App"
    /// cho tương thích ngược với chỗ gọi cũ chưa biết khái niệm loại gói.
    /// </summary>
    Task<SubscriptionDto?> GetActiveSubscriptionAsync(Guid customerId, string category = "App");
    Task<SubscriptionPlanDto> CreatePlanAsync(CreateSubscriptionPlanRequest request);
    Task<SubscriptionPlanDto> UpdatePlanAsync(Guid id, UpdateSubscriptionPlanRequest request);
    Task DeletePlanAsync(Guid id);
    /// <summary>
    /// Đăng ký gói cho người đang đăng nhập. Không nhận customerId từ client — ai gọi thì
    /// gói thuộc về người đó. Loại gói lấy từ chính gói được chọn, không cần truyền riêng.
    /// </summary>
    Task<SubscriptionDto> SubscribeAsync(Guid customerId, SubscribeRequest request);

    Task<SubscriptionDto> CreateSubscriptionAsync(CreateSubscriptionRequest request);
    Task<SubscriptionDto> CancelSubscriptionAsync(Guid id);
}
