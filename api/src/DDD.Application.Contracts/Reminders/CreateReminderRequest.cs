namespace DDD.Reminders;

public class CreateReminderRequest
{
    public string Title { get; set; } = string.Empty;
    public string? Message { get; set; }

    /// <summary>Bỏ trống = 5 (tự đặt).</summary>
    public int? ReminderType { get; set; }

    public Guid? RelatedId { get; set; }
    public DateTime RemindAt { get; set; }
}
