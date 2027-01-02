namespace DDD.Notifications;

public interface IAppNotificationRepository
{
    /// <summary>Mới nhất trước.</summary>
    Task<IReadOnlyList<AppNotification>> GetLatestAsync(Guid customerId, int count);

    /// <summary>Lưu, và bỏ những thông báo quá cũ của người này.</summary>
    Task AddAsync(AppNotification notification);

    /// <summary>Đánh dấu đã đọc các thông báo tới hết <paramref name="upTo"/>.</summary>
    Task MarkReadAsync(Guid customerId, DateTime upTo);
}
