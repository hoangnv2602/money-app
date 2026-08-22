using DDD.Devices;

namespace DDD.Auth;

public class RegisterRequest
{
    public string Email { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;
    public string FullName { get; set; } = string.Empty;
    public string? PhoneNumber { get; set; }

    /// <summary>
    /// Bắt buộc: đăng ký xong là app vào thẳng màn hình chính với refresh token, nên thiết
    /// bị phải được ghi nhận ngay như lúc đăng nhập.
    /// </summary>
    public DeviceRegistrationDto? Device { get; set; }
}
