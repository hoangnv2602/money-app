namespace DDD.Devices;

/// <summary>
/// Thông tin thiết bị gửi kèm lúc đăng nhập/đăng ký. Bắt buộc với tài khoản khách hàng:
/// không có <see cref="DeviceId"/> thì không đếm được thiết bị, và hạn mức theo gói trở
/// thành vô nghĩa.
/// </summary>
public class DeviceRegistrationDto
{
    public string DeviceId { get; set; } = string.Empty;

    public string? DeviceName { get; set; }

    public string? Platform { get; set; }

    /// <summary>Bỏ trống được — app có thể chưa xin quyền nhận thông báo.</summary>
    public string? FcmToken { get; set; }
}
