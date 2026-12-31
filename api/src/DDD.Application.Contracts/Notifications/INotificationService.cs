namespace DDD.Notifications;

/// <summary>
/// Payload sent when a new user registers (mobile app)
/// </summary>
public record NewUserRegisteredEvent(
    Guid UserId,
    string FullName,
    string Email,
    DateTime CreatedAt
);

/// <summary>
/// Interface for pushing real-time notifications to connected admin clients.
/// Implementation lives in DDD.HttpApi.Host (SignalR is a hosting concern).
/// </summary>
public interface INotificationService
{
    /// <summary>
    /// Broadcast new user registration event to all connected admin web clients.
    /// </summary>
    Task NotifyNewUserRegisteredAsync(NewUserRegisteredEvent @event);

    /// <summary>
    /// Báo có đơn chuyển khoản chờ đối chiếu. Không kèm nội dung vì mọi quản trị đang mở trang đều
    /// nhận, kể cả người không có quyền xem thanh toán. Lỗi gửi được bỏ qua, không ném ra ngoài.
    /// </summary>
    Task NotifyTransferReportedAsync();
}
