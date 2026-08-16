namespace DDD.Application.Contracts.Auth;

public class LoginRequest
{
    public string Email { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;
}

public class LoginResponse
{
    public string AccessToken { get; set; } = string.Empty;
    public string RefreshToken { get; set; } = string.Empty;
    public DateTime ExpiresAt { get; set; }
    public CustomerDto? Customer { get; set; }
    public AdminDto? Admin { get; set; }
}

public class RefreshTokenRequest
{
    public string RefreshToken { get; set; } = string.Empty;
}

public class RegisterRequest
{
    public string Email { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;
    public string FullName { get; set; } = string.Empty;
    public string? PhoneNumber { get; set; }
}

public class AdminRegisterRequest
{
    public string Email { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;
    public string FullName { get; set; } = string.Empty;
    public string? PhoneNumber { get; set; }
    public Guid? RoleId { get; set; }
}

public class CustomerDto
{
    public Guid Id { get; set; }
    public string Email { get; set; } = string.Empty;
    public string FullName { get; set; } = string.Empty;
    public string? PhoneNumber { get; set; }
    public string? AvatarUrl { get; set; }
    public bool EmailVerified { get; set; }
}

public class AdminDto
{
    public Guid Id { get; set; }
    public string Email { get; set; } = string.Empty;
    public string FullName { get; set; } = string.Empty;
    public string? PhoneNumber { get; set; }
    public string? AvatarUrl { get; set; }
    public string RoleName { get; set; } = string.Empty;
    public Guid? RoleId { get; set; }
}
/// <summary>
/// Hồ sơ của người đang đăng nhập. Đúng một trong hai trường có giá trị, tuỳ token là
/// của app mobile (customer) hay web admin.
/// </summary>
public class CurrentUserDto
{
    public CustomerDto? Customer { get; set; }
    public AdminDto? Admin { get; set; }

    public bool IsAdmin => Admin != null;
}

/// <summary>
/// Đổi mật khẩu khi đang đăng nhập. Khác luồng quên mật khẩu: phải biết mật khẩu cũ.
/// </summary>
public class ChangePasswordRequest
{
    public string CurrentPassword { get; set; } = string.Empty;
    public string NewPassword { get; set; } = string.Empty;
}

public class LogoutRequest
{
    /// <summary>Bỏ trống = thu hồi mọi phiên của tài khoản.</summary>
    public string? RefreshToken { get; set; }
}

public class ForgotPasswordRequest
{
    public string Email { get; set; } = string.Empty;
}

public class ResetPasswordRequest
{
    public string Token { get; set; } = string.Empty;
    public string NewPassword { get; set; } = string.Empty;
}
