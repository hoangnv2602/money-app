namespace DDD.Devices;

public class UpdateFcmTokenRequest
{
    /// <summary>Id thiết bị do client sinh, không phải khoá chính của bảng.</summary>
    public string DeviceId { get; set; } = string.Empty;

    /// <summary>Chuỗi rỗng = thiết bị này không nhận push nữa.</summary>
    public string? FcmToken { get; set; }
}
