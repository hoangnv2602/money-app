using Api.Src.Application.Auth.DTOs;
using Api.Src.Domain.Interfaces.Repositories;
using Api.Src.Infrastructure.Services;
using Api.Src.Domain.Entities;
using Api.Shared.Application.Common;

namespace Api.Src.Application.Auth.Services;

public interface ICustomerAuthService
{
    Task<Result<AuthResponse>> RegisterAsync(RegisterRequest request, CancellationToken ct = default);
    Task<Result<AuthResponse>> LoginAsync(LoginRequest request, CancellationToken ct = default);
    Task<Result<TokenResponse>> RefreshTokenAsync(string refreshToken, CancellationToken ct = default);
    Task<Result<MessageResponse>> VerifyEmailAsync(VerifyEmailRequest request, CancellationToken ct = default);
    Task<Result<MessageResponse>> LogoutAsync(int customerId, CancellationToken ct = default);
}

public class CustomerAuthService : ICustomerAuthService
{
    private readonly ICustomerRepository _customerRepository;
    private readonly IRefreshTokenRepository _refreshTokenRepository;
    private readonly JwtService _jwtService;
    private readonly IEmailService _emailService;
    private readonly IPasswordHasher _passwordHasher;
    private readonly AppSettings _appSettings;
    private readonly ILogger<CustomerAuthService> _logger;

    public CustomerAuthService(
        ICustomerRepository customerRepository,
        IRefreshTokenRepository refreshTokenRepository,
        JwtService jwtService,
        IEmailService emailService,
        IPasswordHasher passwordHasher,
        AppSettings appSettings,
        ILogger<CustomerAuthService> logger)
    {
        _customerRepository = customerRepository;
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
        if (await _customerRepository.EmailExistsAsync(request.Email, ct))
        {
            return Result<AuthResponse>.Failure("Email đã được sử dụng", "DUPLICATE_EMAIL");
        }

        // Create customer (not admin)
        var customer = new global::Api.Src.Domain.Entities.Customer
        {
            Email = request.Email.ToLower().Trim(),
            PasswordHash = _passwordHasher.HashPassword(request.Password),
            FullName = request.FullName.Trim(),
            PhoneNumber = request.PhoneNumber?.Trim(),
            IsEmailVerified = false,
            IsPhoneVerified = false,
            IsActive = true,
            EmailVerificationToken = Guid.NewGuid().ToString("N"),
            EmailVerificationTokenExpiry = DateTime.UtcNow.AddHours(24),
            CreationTime = DateTime.UtcNow
        };

        await _customerRepository.AddAsync(customer, ct);

        // Generate tokens
        // Use customer ID as subject for JWT
        var accessToken = _jwtService.GenerateAccessToken(customer.Id, customer.Email, new string[] { "customer" });
        var refreshToken = _jwtService.GenerateRefreshToken();

        // Save refresh token with customer ID
        await SaveRefreshTokenAsync(customer.Id, refreshToken, ct);

        // Send verification email (async, don't wait)
        var verificationLink = $"{_appSettings.ClientUrl}/verify-email?token={customer.EmailVerificationToken}";
        _ = _emailService.SendVerificationEmailAsync(customer.Email, customer.FullName, verificationLink);

        _logger.LogInformation("Customer registered successfully: {Email}", customer.Email);

        return Result<AuthResponse>.Success(new AuthResponse
        {
            AccessToken = accessToken,
            RefreshToken = refreshToken,
            Customer = MapToCustomerDto(customer)
        });
    }

    public async Task<Result<AuthResponse>> LoginAsync(LoginRequest request, CancellationToken ct = default)
    {
        var customer = await _customerRepository.GetByEmailAsync(request.Email, ct);
        
        if (customer == null)
        {
            return Result<AuthResponse>.Failure("Email hoặc mật khẩu không đúng", "INVALID_CREDENTIALS");
        }

        if (!customer.IsActive)
        {
            return Result<AuthResponse>.Failure("Tài khoản đã bị vô hiệu hóa", "ACCOUNT_DISABLED");
        }

        if (!customer.PasswordHash?.StartsWith("$2") ?? true)
        {
            return Result<AuthResponse>.Failure("Tài khoản chưa đặt mật khẩu", "NO_PASSWORD");
        }

        var passwordValid = _passwordHasher.VerifyPassword(request.Password, customer.PasswordHash);
        if (!passwordValid)
        {
            return Result<AuthResponse>.Failure("Email hoặc mật khẩu không đúng", "INVALID_CREDENTIALS");
        }

        // Generate tokens
        var accessToken = _jwtService.GenerateAccessToken(customer.Id, customer.Email, new string[] { "customer" });
        var refreshToken = _jwtService.GenerateRefreshToken();

        // Revoke old refresh tokens and save new one
        await _refreshTokenRepository.RevokeAllByCustomerIdAsync(customer.Id, null, ct);
        await SaveRefreshTokenAsync(customer.Id, refreshToken, ct);

        _logger.LogInformation("Customer logged in successfully: {Email}", customer.Email);

        return Result<AuthResponse>.Success(new AuthResponse
        {
            AccessToken = accessToken,
            RefreshToken = refreshToken,
            Customer = MapToCustomerDto(customer)
        });
    }

    public async Task<Result<TokenResponse>> RefreshTokenAsync(string refreshToken, CancellationToken ct = default)
    {
        var storedToken = await _refreshTokenRepository.GetByTokenAsync(refreshToken, ct);
        
        if (storedToken == null)
        {
            return Result<TokenResponse>.Failure("Token không hợp lệ", "INVALID_TOKEN");
        }

        // Check if token is expired
        if (storedToken.ExpiresAt <= DateTime.UtcNow)
        {
            return Result<TokenResponse>.Failure("Token đã hết hạn", "TOKEN_EXPIRED");
        }

        // Get customer to generate new tokens
        var customer = await _customerRepository.GetByIdAsync(storedToken.CustomerId ?? 0, ct);
        if (customer == null || !customer.IsActive)
        {
            return Result<TokenResponse>.Failure("Tài khoản không hợp lệ", "INVALID_ACCOUNT");
        }

        // Generate new tokens
        var newAccessToken = _jwtService.GenerateAccessToken(customer.Id, customer.Email, new string[] { "customer" });
        var newRefreshToken = _jwtService.GenerateRefreshToken();

        // Revoke old and save new
        storedToken.RevokedAt = DateTime.UtcNow;
        storedToken.ReplacedByToken = newRefreshToken;
        await _refreshTokenRepository.RevokeAsync(refreshToken, null, ct);
        await SaveRefreshTokenAsync(customer.Id, newRefreshToken, ct);

        return Result<TokenResponse>.Success(new TokenResponse
        {
            AccessToken = newAccessToken,
            RefreshToken = newRefreshToken
        });
    }

    public async Task<Result<MessageResponse>> VerifyEmailAsync(VerifyEmailRequest request, CancellationToken ct = default)
    {
        var customer = await _customerRepository.GetByEmailVerificationTokenAsync(request.Token, ct);
        
        if (customer == null)
        {
            return Result<MessageResponse>.Failure("Token không hợp lệ hoặc đã hết hạn", "INVALID_TOKEN");
        }

        customer.IsEmailVerified = true;
        customer.EmailVerificationToken = null;
        customer.EmailVerificationTokenExpiry = null;
        await _customerRepository.UpdateAsync(customer, ct);

        return Result<MessageResponse>.Success(new MessageResponse { Message = "Email đã được xác thực thành công" });
    }

    public async Task<Result<MessageResponse>> LogoutAsync(int customerId, CancellationToken ct = default)
    {
        await _refreshTokenRepository.RevokeAllByCustomerIdAsync(customerId, null, ct);
        _logger.LogInformation("Customer logged out successfully: {CustomerId}", customerId);
        return Result<MessageResponse>.Success(new MessageResponse { Message = "Đăng xuất thành công" });
    }

    private async Task SaveRefreshTokenAsync(int customerId, string refreshToken, CancellationToken ct)
    {
        var token = new RefreshToken
        {
            CustomerId = customerId,
            Token = refreshToken,
            ExpiresAt = DateTime.UtcNow.AddDays(30),
            IsDeleted = false,
            CreationTime = DateTime.UtcNow
        };
        await _refreshTokenRepository.AddAsync(token, ct);
    }

    private static global::Api.Src.Application.Auth.DTOs.CustomerDto MapToCustomerDto(Api.Src.Domain.Entities.Customer customer)
    {
        return new CustomerDto
        {
            Id = customer.Id,
            Email = customer.Email,
            FullName = customer.FullName,
            PhoneNumber = customer.PhoneNumber,
            AvatarUrl = customer.AvatarUrl,
            IsEmailVerified = customer.IsEmailVerified,
            IsPhoneVerified = customer.IsPhoneVerified,
            IsActive = customer.IsActive,
            IsKycVerified = customer.IsKycVerified,
            CreatedAt = customer.CreationTime
        };
    }
}