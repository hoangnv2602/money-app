namespace DDD.Abstractions.Infrastructure;

/// <summary>Gửi push notification tới một nhóm thiết bị qua token FCM của chúng.</summary>
public interface IPushNotificationService
{
    /// <summary>
    /// Không throw khi gửi thất bại (token hết hạn, chưa cấu hình Firebase...) — luồng
    /// nghiệp vụ gọi vào đây (nhắc nhở, giao dịch định kỳ) không nên fail chỉ vì push
    /// không gửi được, giống cách <c>IEmailService</c> nuốt lỗi SMTP.
    /// </summary>
    Task SendToDeviceTokensAsync(
        IReadOnlyCollection<string> deviceTokens,
        string title,
        string body,
        IDictionary<string, string>? data = null,
        CancellationToken cancellationToken = default);

    /// <summary>
    /// Báo cho app đang mở biết có dữ liệu mới để tự nạp lại; máy không hiện gì. Cũng không throw.
    /// </summary>
    Task SendSignalAsync(IReadOnlyCollection<string> deviceTokens, string type);
}
