namespace DDD.Notifications;

public interface IAppNotificationService
{
    /// <summary>Những thông báo gần nhất app đã gửi cho người đang đăng nhập, mới nhất trước.</summary>
    Task<List<AppNotificationDto>> GetMineAsync();

    /// <exception cref="ArgumentException">Mốc thời gian thiếu múi giờ.</exception>
    Task MarkReadAsync(MarkNotificationsReadRequest request);
}
