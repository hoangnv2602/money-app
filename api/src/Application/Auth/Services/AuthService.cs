using Api.Src.Application.Auth.DTOs;
using Api.Src.Infrastructure.Services;
using Api.Src.Domain.Interfaces.Repositories;
using Api.Src.Domain.Entities;
using Api.Shared.Application.Common;

namespace Api.Src.Application.Auth.Services;

public interface IAuthService
{
    Task<Result<AuthResponse>> RegisterAsync(RegisterRequest request, CancellationToken ct = default);
    Task<Result<AuthResponse>> LoginAsync(LoginRequest request, CancellationToken ct = default);
    Task<Result<TokenResponse>> RefreshTokenAsync(string refreshToken, CancellationToken ct = default);
    Task<Result<MessageResponse>> ForgotPasswordAsync(ForgotPasswordRequest request, CancellationToken ct = default);
    Task<Result<MessageResponse>> ResetPasswordAsync(ResetPasswordRequest request, CancellationToken ct = default);
    Task<Result<MessageResponse>> VerifyEmailAsync(VerifyEmailRequest request, CancellationToken ct = default);
    Task<Result<MessageResponse>> LogoutAsync(int adminId, CancellationToken ct = default);
}

public class AuthService : IAuthService
{
    private readonly IAdminRepository _adminRepository;
    private readonly IRefreshTokenRepository _refreshTokenRepository;
    private readonly JwtService _jwtService;
    private readonly IEmailService _emailService;
    private readonly IPasswordHasher _passwordHasher;
    private readonly AppSettings _appSettings;
    private readonly ILogger<AuthService> _logger;

    public AuthService(
        IAdminRepository adminRepository,
        IRefreshTokenRepository refreshTokenRepository,
        JwtService jwtService,
        IEmailService emailService,
        IPasswordHasher passwordHasher,
        AppSettings appSettings,
        ILogger<AuthService> logger)
    {
        _adminRepository = adminRepository;
        _refreshTokenRepository = refreshTokenRepository;
        _jwtService = jwtService;
        _emailService = emailService;
        _passwordHasher = passwordHasher;
        _appSettings = appSettings;
        _logger = logger;
    }

    public async Task<Result<AuthResponse>> RegisterAsync(RegisterRequest request, CancellationToken ct = default)
    {
        // Check if email already exists
        if (await _adminRepository.EmailExistsAsync(request.Email, ct))
        {
            return Result<AuthResponse>.Failure("Email đã được sử dụng", "DUPLICATE_EMAIL");
        }

        // Create admin
        var admin = new Api.Src.Domain.Entities.Admin
        {
            Email = request.Email.ToLower().Trim(),
            PasswordHash = _passwordHasher.HashPassword(request.Password),
            FullName = request.FullName.Trim(),
            PhoneNumber = request.PhoneNumber?.Trim(),
            IsEmailVerified = false,
            IsActive = true,
            EmailVerificationToken = Guid.NewGuid().ToString("N"),
            EmailVerificationTokenExpiry = DateTime.UtcNow.AddHours(24),
            CreationTime = DateTime.UtcNow
        };

        await _adminRepository.AddAsync(admin, ct);

        // Generate tokens
        var permissions = await _adminRepository.GetPermissionCodesAsync(admin.Id, ct);
        var accessToken = _jwtService.GenerateAccessToken(admin.Id, admin.Email, permissions.ToArray());
        var refreshToken = _jwtService.GenerateRefreshToken();

        // Save refresh token
        await SaveRefreshTokenAsync(admin.Id, refreshToken, ct);

        // Send verification email (async, don't wait)
        var verificationLink = $"{_appSettings.ClientUrl}/verify-email?token={admin.EmailVerificationToken}";
        _ = _emailService.SendVerificationEmailAsync(admin.Email, admin.FullName, verificationLink);

        _logger.LogInformation("Admin registered successfully: {Email}", admin.Email);

        return Result<AuthResponse>.Success(new AuthResponse
        {
            AccessToken = accessToken,
            RefreshToken = refreshToken,
            Admin = MapToAdminDto(admin)
        });
    }

    public async Task<Result<AuthResponse>> LoginAsync(LoginRequest request, CancellationToken ct = default)
    {
        var admin = await _adminRepository.GetByEmailAsync(request.Email, ct);
        
        if (admin == null)
        {
            return Result<AuthResponse>.Failure("Email hoặc mật khẩu không đúng", "INVALID_CREDENTIALS");
        }

        if (!admin.IsActive)
        {
            return Result<AuthResponse>.Failure("Tài khoản đã bị vô hiệu hóa", "ACCOUNT_DISABLED");
        }

        if (!_passwordHasher.VerifyPassword(request.Password, admin.PasswordHash))
        {
            return Result<AuthResponse>.Failure("Email hoặc mật khẩu không đúng", "INVALID_CREDENTIALS");
        }

        // Generate tokens
        var permissions = await _adminRepository.GetPermissionCodesAsync(admin.Id, ct);
        var accessToken = _jwtService.GenerateAccessToken(admin.Id, admin.Email, permissions.ToArray());
        var refreshToken = _jwtService.GenerateRefreshToken();

        // Revoke old refresh tokens and save new one
        await _refreshTokenRepository.RevokeAllByAdminIdAsync(admin.Id, null, ct);
        await SaveRefreshTokenAsync(admin.Id, refreshToken, ct);

        _logger.LogInformation("Admin logged in successfully: {Email}", admin.Email);

        return Result<AuthResponse>.Success(new AuthResponse
        {
            AccessToken = accessToken,
            RefreshToken = refreshToken,
            Admin = MapToAdminDto(admin)
        });
    }

    public async Task<Result<TokenResponse>> RefreshTokenAsync(string refreshToken, CancellationToken ct = default)
    {
        var storedToken = await _refreshTokenRepository.GetByTokenAsync(refreshToken, ct);
        
        if (storedToken == null)
        {
            return Result<TokenResponse>.Failure("Token không hợp lệ", "INVALID_TOKEN");
        }

        if (storedToken.ExpiresAt <= DateTime.UtcNow || storedToken.RevokedAt != null || storedToken.IsDeleted)
        {
            return Result<TokenResponse>.Failure("Token đã hết hạn hoặc bị thu hồi", "TOKEN_EXPIRED");
        }

        var admin = storedToken.Admin;
        
        // Revoke old token
        await _refreshTokenRepository.RevokeAsync(refreshToken, null, ct);

        // Generate new tokens
        var permissions = await _adminRepository.GetPermissionCodesAsync(admin.Id, ct);
        var newAccessToken = _jwtService.GenerateAccessToken(admin.Id, admin.Email, permissions.ToArray());
        var newRefreshToken = _jwtService.GenerateRefreshToken();

        // Save new refresh token
        await SaveRefreshTokenAsync(admin.Id, newRefreshToken, ct);

        return Result<TokenResponse>.Success(new TokenResponse
        {
            AccessToken = newAccessToken,
            RefreshToken = newRefreshToken
        });
    }

    public async Task<Result<MessageResponse>> ForgotPasswordAsync(ForgotPasswordRequest request, CancellationToken ct = default)
    {
        var admin = await _adminRepository.GetByEmailAsync(request.Email, ct);
        
        if (admin == null)
        {
            // Don't reveal that email doesn't exist
            _logger.LogInformation("Forgot password request for non-existent email: {Email}", request.Email);
            return Result<MessageResponse>.Success(new MessageResponse("Nếu email tồn tại trong hệ thống, bạn sẽ nhận được email đặt lại mật khẩu"));
        }

        // Generate password reset token
        admin.PasswordResetToken = Guid.NewGuid().ToString("N");
        admin.PasswordResetTokenExpiry = DateTime.UtcNow.AddHours(1);
        await _adminRepository.UpdateAsync(admin, ct);

        // Send reset email (async, don't wait)
        var resetLink = $"{_appSettings.ClientUrl}/reset-password?token={admin.PasswordResetToken}";
        _ = _emailService.SendPasswordResetEmailAsync(admin.Email, admin.FullName, resetLink);

        _logger.LogInformation("Password reset email sent to: {Email}", admin.Email);

        return Result<MessageResponse>.Success(new MessageResponse("Nếu email tồn tại trong hệ thống, bạn sẽ nhận được email đặt lại mật khẩu"));
    }

    public async Task<Result<MessageResponse>> ResetPasswordAsync(ResetPasswordRequest request, CancellationToken ct = default)
    {
        var admin = await _adminRepository.GetByPasswordResetTokenAsync(request.Token, ct);
        
        if (admin == null)
        {
            return Result<MessageResponse>.Failure("Token đặt lại mật khẩu không hợp lệ hoặc đã hết hạn", "INVALID_TOKEN");
        }

        // Update password
        admin.PasswordHash = _passwordHasher.HashPassword(request.NewPassword);
        admin.PasswordResetToken = null;
        admin.PasswordResetTokenExpiry = null;
        await _adminRepository.UpdateAsync(admin, ct);

        // Revoke all refresh tokens (force re-login)
        await _refreshTokenRepository.RevokeAllByAdminIdAsync(admin.Id, null, ct);

        _logger.LogInformation("Password reset successfully for admin: {Email}", admin.Email);

        return Result<MessageResponse>.Success(new MessageResponse("Mật khẩu đã được đặt lại thành công. Vui lòng đăng nhập lại."));
    }

    public async Task<Result<MessageResponse>> VerifyEmailAsync(VerifyEmailRequest request, CancellationToken ct = default)
    {
        var admin = await _adminRepository.GetByEmailVerificationTokenAsync(request.Token, ct);
        
        if (admin == null)
        {
            return Result<MessageResponse>.Failure("Token xác thực không hợp lệ hoặc đã hết hạn", "INVALID_TOKEN");
        }

        // Update admin
        admin.IsEmailVerified = true;
        admin.EmailVerificationToken = null;
        admin.EmailVerificationTokenExpiry = null;
        await _adminRepository.UpdateAsync(admin, ct);

        _logger.LogInformation("Email verified successfully for admin: {Email}", admin.Email);

        return Result<MessageResponse>.Success(new MessageResponse("Email đã được xác thực thành công"));
    }

    public async Task<Result<MessageResponse>> LogoutAsync(int adminId, CancellationToken ct = default)
    {
        await _refreshTokenRepository.RevokeAllByAdminIdAsync(adminId, null, ct);
        
        _logger.LogInformation("Admin logged out successfully: {AdminId}", adminId);

        return Result<MessageResponse>.Success(new MessageResponse("Đăng xuất thành công"));
    }

    private async Task SaveRefreshTokenAsync(int adminId, string refreshToken, CancellationToken ct)
    {
        var token = new RefreshToken
        {
            AdminId = adminId,
            Token = refreshToken,
            ExpiresAt = DateTime.UtcNow.AddDays(7),
            IsDeleted = false,
            CreationTime = DateTime.UtcNow
        };

        await _refreshTokenRepository.AddAsync(token, ct);
    }

    private static AdminDto MapToAdminDto(Api.Src.Domain.Entities.Admin admin)
    {
        return new AdminDto
        {
            Id = admin.Id,
            Email = admin.Email,
            FullName = admin.FullName,
            AvatarUrl = admin.AvatarUrl,
            PhoneNumber = admin.PhoneNumber,
            IsEmailVerified = admin.IsEmailVerified,
            IsActive = admin.IsActive,
            CreatedAt = admin.CreationTime
        };
    }
}