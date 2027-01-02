using System.ComponentModel.DataAnnotations.Schema;
using System.ComponentModel.DataAnnotations;

namespace DDD.Subscriptions;

public class SubscriptionPlan
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    [Required]
    [MaxLength(100)]
    public string Name { get; set; } = string.Empty;

    [MaxLength(500)]
    public string? Description { get; set; }

    [MaxLength(50)]
    public string PlanType { get; set; } = "Monthly"; // Monthly, Yearly

    /// <summary>
    /// Gói mở khoá tính năng gì: "App" là gói dùng app nói chung (ví/ngân sách không
    /// giới hạn, thêm thiết bị...), "BankLinking" là gói riêng cho việc liên kết ví
    /// ngân hàng. Hai loại độc lập nhau — một khách hàng có thể có cả hai, một, hoặc
    /// không gói nào đang chạy cùng lúc.
    /// </summary>
    [MaxLength(50)]
    public string Category { get; set; } = "App";

    [Column(TypeName = "decimal(18,2)")]
    public decimal Price { get; set; }

    [Column(TypeName = "decimal(18,2)")]
    public decimal? DiscountedPrice { get; set; }

    public int DurationDays { get; set; } = 30;

    /// <summary>
    /// Số thiết bị được đăng nhập cùng lúc. Người chưa có gói nào đang hiệu lực thì dùng
    /// hằng số free tier trong <c>CustomerDeviceService</c>, không phải giá trị ở đây.
    /// </summary>
    public int MaxDevices { get; set; } = 1;

    /// <summary>Mã gói tương ứng trong Play Console. Null là không bán trong app Android.</summary>
    [MaxLength(100)]
    public string? GooglePlayProductId { get; set; }

    public bool IsActive { get; set; } = true;

    public int SortOrder { get; set; } = 0;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }

    // Navigation
    public ICollection<Subscription> Subscriptions { get; set; } = new List<Subscription>();
}
