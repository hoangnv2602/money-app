namespace DDD.Reminders;

public class CreateReminderRequest
{
    /// <summary>
    /// Id do client sinh, dùng khi tạo bản ghi lúc không có mạng. Id đã tồn tại thì trả lại
    /// chính bản ghi đó: hàng đợi ngoại tuyến có thể gửi một thao tác hai lần.
    /// </summary>
    public Guid? Id { get; set; }

    public string Title { get; set; } = string.Empty;
    public string? Message { get; set; }

    /// <summary>Bỏ trống = 5 (tự đặt).</summary>
    public int? ReminderType { get; set; }

    public Guid? RelatedId { get; set; }
    public DateTime RemindAt { get; set; }
}
