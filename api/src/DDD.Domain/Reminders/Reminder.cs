using System.ComponentModel.DataAnnotations;
using DDD.Customers;

namespace DDD.Reminders;

public class Reminder
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    public Guid CustomerId { get; set; }
    public Customer? Customer { get; set; }

    [Required]
    [MaxLength(100)]
    public string Title { get; set; } = string.Empty;

    [MaxLength(500)]
    public string? Message { get; set; }

    public ReminderType ReminderType { get; set; }

    /// <summary>
    /// Id của bản ghi liên quan; bảng nào là do <see cref="ReminderType"/> quyết định.
    /// Cố ý không đặt FK vì trỏ được tới nhiều bảng — đổi lại, khi bản ghi gốc bị xoá thì
    /// nhắc nhở thành mồ côi, nên chỗ gửi nhắc nhở phải kiểm tra bản ghi còn tồn tại không.
    /// </summary>
    public Guid? RelatedId { get; set; }

    public DateTime RemindAt { get; set; }

    /// <summary>Người dùng đã đánh dấu làm xong.</summary>
    public bool IsSent { get; set; } = false;

    /// <summary>
    /// Lúc job nền xử lý lời nhắc này; null = chưa tới lượt. Tách khỏi <see cref="IsSent"/>:
    /// trước đây dùng chung một cờ nên việc nào vừa tới hạn cũng tự nhảy sang "đã xong".
    /// </summary>
    public DateTime? NotifiedAt { get; set; }

    public bool IsActive { get; set; } = true;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
