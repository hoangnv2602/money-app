namespace DDD.Auth;

/// <summary>
/// Token lifetimes, bound from the "JWT" configuration section.
/// </summary>
public class AuthOptions
{
    public const string SectionName = "JWT";

    public int AccessTokenLifetimeMinutes { get; set; } = 60;

    public int RefreshTokenLifetimeDays { get; set; } = 7;

    /// <summary>Hiệu lực của link đặt lại mật khẩu.</summary>
    public int PasswordResetTokenLifetimeMinutes { get; set; } = 60;

    /// <summary>
    /// Trang nhận token đặt lại mật khẩu, ví dụ http://localhost:3000/reset-password.
    /// Link gửi trong mail là "{ResetPasswordUrl}?token=...".
    /// </summary>
    public string ResetPasswordUrl { get; set; } = "http://localhost:3000/reset-password";

    /// <summary>
    /// Trang đặt lại mật khẩu cho khách hàng, nằm ở bản web của họ. Bỏ trống thì dùng chung
    /// <see cref="ResetPasswordUrl"/> của trang quản trị.
    /// </summary>
    public string? CustomerResetPasswordUrl { get; set; }
}
