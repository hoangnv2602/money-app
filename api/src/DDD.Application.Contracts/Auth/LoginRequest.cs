using DDD.Devices;

namespace DDD.Auth;

public class LoginRequest
{
    public string Email { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;

    /// <summary>
    /// Bắt buộc với tài khoản khách hàng, bỏ qua với tài khoản quản trị (web admin không
    /// bị giới hạn thiết bị).
    /// </summary>
    public DeviceRegistrationDto? Device { get; set; }

    /// <summary>
    /// Thiết bị mà người dùng chọn đăng xuất để nhường chỗ, sau khi nhận
    /// <c>DEVICE_LIMIT_REACHED</c>. Server kiểm mật khẩu trước rồi mới thu hồi.
    ///
    /// Có trường này vì lúc bị chặn người dùng chưa có token: không gọi được
    /// <c>DELETE /api/devices/{id}</c> để tự dọn chỗ.
    /// </summary>
    public Guid? RevokeDeviceId { get; set; }
}
