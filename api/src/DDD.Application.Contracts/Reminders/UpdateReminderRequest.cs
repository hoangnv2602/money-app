namespace DDD.Reminders;

public class UpdateReminderRequest
{
    public string? Title { get; set; }
    public string? Message { get; set; }
    public DateTime? RemindAt { get; set; }

    /// <summary>Đánh dấu đã xử lý xong lời nhắc.</summary>
    public bool? IsSent { get; set; }

    /// <summary>Tắt lời nhắc mà không xoá.</summary>
    public bool? IsActive { get; set; }
}
