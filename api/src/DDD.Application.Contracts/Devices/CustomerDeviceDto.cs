namespace DDD.Devices;

public class CustomerDeviceDto
{
    public Guid Id { get; set; }

    /// <summary>Id do client sinh. App so với id của chính nó để biết dòng nào là "thiết bị này".</summary>
    public string DeviceId { get; set; } = string.Empty;

    public string? DeviceName { get; set; }
    public string? Platform { get; set; }

    /// <summary>App không cần token của thiết bị khác, chỉ cần biết đã đăng ký nhận push chưa.</summary>
    public bool HasFcmToken { get; set; }

    public DateTime CreatedAt { get; set; }
    public DateTime LastSeenAt { get; set; }

    /// <summary>Tính sẵn ở server để mọi client hiện cùng một con số.</summary>
    public int DaysSinceLastSeen { get; set; }

    /// <summary>True nếu đây chính là thiết bị đang gọi request.</summary>
    public bool IsCurrentDevice { get; set; }
}
