namespace DDD.Notifications;

public class MarkNotificationsReadRequest
{
    /// <summary><c>createdAt</c> của thông báo mới nhất đã hiện, để cái tới sau đó vẫn còn là chưa đọc.</summary>
    public DateTime UpTo { get; set; }
}
