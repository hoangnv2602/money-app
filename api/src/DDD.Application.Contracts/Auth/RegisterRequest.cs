using DDD.Devices;

namespace DDD.Auth;

public class RegisterRequest
{
    public string Email { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;
    public string FullName { get; set; } = string.Empty;
    public string? PhoneNumber { get; set; }

    /// <summary>Mã 6 số nhận qua email, xin ở <c>POST /api/auth/register/code</c>.</summary>
    public string Code { get; set; } = string.Empty;

    /// <summary>
    /// Bắt buộc: đăng ký xong là app vào thẳng màn hình chính với refresh token, nên thiết
    /// bị phải được ghi nhận ngay như lúc đăng nhập.
    /// </summary>
    public DeviceRegistrationDto? Device { get; set; }
}
