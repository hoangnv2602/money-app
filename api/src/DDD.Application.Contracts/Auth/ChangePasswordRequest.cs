namespace DDD.Auth;

/// <summary>
/// Đổi mật khẩu khi đang đăng nhập. Khác luồng quên mật khẩu: phải biết mật khẩu cũ.
/// </summary>
public class ChangePasswordRequest
{
    public string CurrentPassword { get; set; } = string.Empty;
    public string NewPassword { get; set; } = string.Empty;
}
