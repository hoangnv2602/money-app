using DDD.Customers;

namespace DDD.Notifications;

/// <summary>
/// Một thông báo app đã gửi, để người dùng xem lại. Lưu cả khi không máy nào nhận được push: máy chưa cho phép
/// thông báo thì đây là chỗ duy nhất họ thấy.
/// </summary>
public class AppNotification
{
    public Guid Id { get; set; } = Guid.NewGuid();

    public Guid CustomerId { get; set; }
    public Customer? Customer { get; set; }

    /// <summary>Cùng giá trị với <c>type</c> trong push; client dùng để biết mở màn nào.</summary>
    public string Type { get; set; } = string.Empty;

    /// <summary>Không đặt FK: trỏ tới nhiều bảng, và bản ghi gốc mất thì thông báo vẫn còn ý nghĩa.</summary>
    public string? RelatedId { get; set; }

    /// <summary>Đúng chữ đã gửi, theo ngôn ngữ của người nhận lúc đó.</summary>
    public string Title { get; set; } = string.Empty;
    public string Body { get; set; } = string.Empty;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? ReadAt { get; set; }
}
