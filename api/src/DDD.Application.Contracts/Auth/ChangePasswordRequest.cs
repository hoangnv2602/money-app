namespace DDD.Auth;

/// <summary>
/// Đổi mật khẩu khi đang đăng nhập. Khác luồng quên mật khẩu: phải biết mật khẩu cũ.
/// </summary>
public class ChangePasswordRequest
{
    public string CurrentPassword { get; set; } = string.Empty;
    public string NewPassword { get; set; } = string.Empty;

    /// <summary>
    /// True (mặc định): thu hồi refresh token của mọi thiết bị, kể cả thiết bị đang gọi
    /// — buộc đăng nhập lại khắp nơi. False: chỉ đổi mật khẩu, giữ nguyên mọi phiên
    /// đang đăng nhập.
    /// </summary>
    public bool LogoutAllDevices { get; set; } = true;
}
