using DDD.Customers;
using DDD.Subscriptions;

namespace DDD.Payments;

/// <summary>Một lần khách mua gói bằng chuyển khoản vào tài khoản công ty.</summary>
public class TransferOrder
{
    public Guid Id { get; set; } = Guid.NewGuid();

    public Guid CustomerId { get; set; }
    public Customer? Customer { get; set; }

    public Guid SubscriptionPlanId { get; set; }
    public SubscriptionPlan? SubscriptionPlan { get; set; }

    /// <summary>Mã khách ghi vào nội dung chuyển khoản; thứ duy nhất trên sao kê cho biết tiền của ai.</summary>
    public string Code { get; set; } = string.Empty;

    /// <summary>Giá lúc tạo đơn. Gói đổi giá sau đó thì khách vẫn trả đúng số đã thấy.</summary>
    public decimal Amount { get; set; }

    public TransferOrderStatus Status { get; set; } = TransferOrderStatus.Pending;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? ReportedAt { get; set; }
    public DateTime? ProcessedAt { get; set; }

    /// <summary>Quản trị viên đã xác nhận hoặc từ chối.</summary>
    public Guid? ProcessedBy { get; set; }
}
