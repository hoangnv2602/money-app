using System.ComponentModel.DataAnnotations;
using DDD.Customers;
using DDD.Payments;

namespace DDD.Subscriptions;

/// <summary>
/// Một lần đăng ký gói ở cửa hàng ứng dụng. Cửa hàng tự thu tiền mỗi kỳ dưới cùng một mã mua hàng, nên phải giữ
/// mã lại để hỏi tiếp; mỗi kỳ đã trả là một <see cref="Subscription"/>.
/// </summary>
public class StorePurchase
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    public Guid CustomerId { get; set; }
    public Customer? Customer { get; set; }

    /// <summary>Kỳ đang dùng. Null khi chưa từng mở được gói.</summary>
    public Guid? SubscriptionId { get; set; }
    public Subscription? Subscription { get; set; }

    public string Store { get; set; } = PaymentMethods.GooglePlay;
    public string ProductId { get; set; } = string.Empty;
    public string PurchaseToken { get; set; } = string.Empty;
    public string State { get; set; } = string.Empty;
    public DateTime? ExpiresAt { get; set; }

    /// <summary>Lúc phải hỏi lại cửa hàng. Null là đã kết thúc hẳn.</summary>
    public DateTime? NextCheckAt { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }
}
