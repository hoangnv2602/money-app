namespace DDD.Subscriptions;

/// <summary>
/// Hai loại gói độc lập nhau — xem <c>SubscriptionPlan.Category</c>. Không dùng enum vì
/// cột lưu chuỗi (cùng cách làm với <c>Status</c>/<c>PlanType</c>), gom hằng số vào đây
/// để khỏi gõ tay chuỗi rải rác và gõ sai. Đặt ở Domain.Shared (không phải Domain) vì
/// Application.Contracts cần dùng làm giá trị mặc định cho request, mà Contracts chỉ
/// được phép phụ thuộc Domain.Shared, không phụ thuộc Domain.
/// </summary>
public static class SubscriptionPlanCategories
{
    public const string App = "App";
    public const string BankLinking = "BankLinking";
}
