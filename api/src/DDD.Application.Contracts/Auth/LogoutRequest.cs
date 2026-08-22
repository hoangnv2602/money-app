namespace DDD.Auth;

public class LogoutRequest
{
    /// <summary>Bỏ trống = thu hồi mọi phiên của tài khoản.</summary>
    public string? RefreshToken { get; set; }
}
