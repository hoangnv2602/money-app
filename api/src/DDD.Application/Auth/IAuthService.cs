using DDD.Application.Contracts.Abstractions.Infrastructure;
using DDD.Application.Contracts.Auth;
using LoginResponse = DDD.Application.Contracts.Auth.LoginResponse;

namespace DDD.Application.Auth;

public interface IAuthService
{
    Task<LoginResponse> LoginAsync(string email, string password);
    Task<LoginResponse> RegisterAsync(string email, string password, string fullName, string? phoneNumber);
    Task<LoginResponse> AdminRegisterAsync(string email, string password, string fullName, string? phoneNumber, Guid? roleId);
    Task<LoginResponse> RefreshTokenAsync(string refreshToken);

    /// <summary>Hồ sơ của chính người đang gọi, suy từ token chứ không nhận id từ client.</summary>
    Task<CurrentUserDto> GetCurrentUserAsync();

    /// <summary>Thu hồi refresh token của phiên hiện tại; bỏ trống thì thu hồi mọi phiên.</summary>
    Task LogoutAsync(string? refreshToken);
    /// <summary>
    /// Đổi mật khẩu của chính người đang đăng nhập. Sai mật khẩu hiện tại thì từ chối,
    /// đổi xong thu hồi mọi phiên để thiết bị khác phải đăng nhập lại.
    /// </summary>
    Task ChangePasswordAsync(string currentPassword, string newPassword);

    Task ForgotPasswordAsync(string email);
    Task ResetPasswordAsync(string token, string newPassword);
}
