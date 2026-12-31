using DDD.Payments;

namespace DDD.Subscriptions;

/// <summary>Đăng ký gói cho chính người đang đăng nhập; customerId lấy từ token.</summary>
public class SubscribeRequest
{
    public Guid SubscriptionPlanId { get; set; }
    public string PaymentMethod { get; set; } = PaymentMethods.Manual;
    public string? PaymentId { get; set; }
}
