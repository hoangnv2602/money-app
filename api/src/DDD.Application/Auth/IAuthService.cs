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
    Task ForgotPasswordAsync(string email);
    Task ResetPasswordAsync(string token, string newPassword);
}
