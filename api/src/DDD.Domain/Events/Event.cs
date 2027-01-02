using System.ComponentModel.DataAnnotations;
using DDD.Customers;
using DDD.Wallets;

namespace DDD.Events;

/// <summary>
/// Sự kiện gom giao dịch của một dịp riêng (chuyến đi, đám cưới). Không lưu tổng đã tiêu:
/// con số đó tính từ các giao dịch mang <c>EventId</c>, lưu riêng là lệch ngay lần sửa đầu.
/// </summary>
public class Event
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    public Guid CustomerId { get; set; }
    public Customer? Customer { get; set; }

    [Required]
    [MaxLength(100)]
    public string Name { get; set; } = string.Empty;

    /// <summary>Ngày lịch, 00:00 UTC.</summary>
    public DateTime StartDate { get; set; }

    /// <summary>Ngày cuối (bao gồm); null = chưa biết khi nào xong.</summary>
    public DateTime? EndDate { get; set; }

    /// <summary>Chỉ gom giao dịch của ví này, và ai dùng chung ví cũng thấy sự kiện; null = mọi ví của mình, chỉ mình thấy.</summary>
    public Guid? WalletId { get; set; }
    public Wallet? Wallet { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
