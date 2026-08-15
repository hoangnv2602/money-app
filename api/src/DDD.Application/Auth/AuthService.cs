using System.Security.Cryptography;
using DDD.Application.Contracts.Abstractions;
using DDD.Application.Contracts.Exceptions;
using DDD.Domain.Interfaces.Repositories;
using DDD.Application.Contracts.Abstractions.Infrastructure;
using DDD.Application.Contracts.Notification;
using DDD.Application.Contracts.Auth;
using LoginResponse = DDD.Application.Contracts.Auth.LoginResponse;

namespace DDD.Application.Auth;

public class AuthService : IAuthService
{
    private readonly ICustomerRepository _customerRepository;
    private readonly IAdminRepository _adminRepository;
    private readonly IRoleRepository _roleRepository;
    private readonly IRefreshTokenRepository _refreshTokenRepository;
    private readonly IPasswordHasher _passwordHasher;
    private readonly IJwtService _jwtService;
    private readonly INotificationService _notificationService;
    private readonly AuthOptions _authOptions;
    private readonly ICurrentUser _currentUser;
    private readonly IPasswordResetTokenRepository _passwordResetTokenRepository;
    private readonly IEmailService _emailService;

    public AuthService(
        ICustomerRepository customerRepository,
        IAdminRepository adminRepository,
        IRoleRepository roleRepository,
        IRefreshTokenRepository refreshTokenRepository,
        IPasswordHasher passwordHasher,
        IJwtService jwtService,
        INotificationService notificationService,
        AuthOptions authOptions,
        ICurrentUser currentUser,
        IPasswordResetTokenRepository passwordResetTokenRepository,
        IEmailService emailService)
    {
        _customerRepository = customerRepository;
        _adminRepository = adminRepository;
        _roleRepository = roleRepository;
        _refreshTokenRepository = refreshTokenRepository;
        _passwordHasher = passwordHasher;
        _jwtService = jwtService;
        _notificationService = notificationService;
        _authOptions = authOptions;
        _currentUser = currentUser;
        _passwordResetTokenRepository = passwordResetTokenRepository;
        _emailService = emailService;
    }

    public async Task<LoginResponse> LoginAsync(string email, string password)
    {
        // Try admin first
        var admin = await _adminRepository.GetByEmailAsync(email);
        if (admin != null)
        {
            var isValid = _passwordHasher.Verify(password, admin.PasswordHash);
            if (!isValid)
                throw new InvalidOperationException("Invalid email or password");

            admin.LastLoginAt = DateTime.UtcNow;
            await _adminRepository.UpdateAsync(admin);

            var token = _jwtService.GenerateToken(
                userId: admin.Id,
                email: admin.Email,
                role: admin.Role?.Name ?? "Admin",
                customerId: null
            );

            return new LoginResponse
            {
                AccessToken = token,
                RefreshToken = "",
                ExpiresAt = DateTime.UtcNow.AddMinutes(_authOptions.AccessTokenLifetimeMinutes),
                Admin = new DDD.Application.Contracts.Auth.AdminDto
                {
                    Id = admin.Id,
                    Email = admin.Email,
                    FullName = admin.FullName,
                    PhoneNumber = admin.PhoneNumber,
                    AvatarUrl = admin.AvatarUrl,
                    RoleId = admin.RoleId
                }
            };
        }

        // Try customer
        var customer = await _customerRepository.GetByEmailAsync(email);
        if (customer == null)
            throw new InvalidOperationException("Invalid email or password");

        var customerValid = _passwordHasher.Verify(password, customer.PasswordHash);
        if (!customerValid)
            throw new InvalidOperationException("Invalid email or password");

        customer.LastLoginAt = DateTime.UtcNow;
        await _customerRepository.UpdateAsync(customer);

        var customerToken = _jwtService.GenerateToken(
            userId: customer.Id,
            email: customer.Email,
            role: "Customer",
            customerId: customer.Id
        );

        var refreshToken = await IssueRefreshTokenAsync(customer.Id);

        return new LoginResponse
        {
            AccessToken = customerToken,
            RefreshToken = refreshToken.Token,
            ExpiresAt = DateTime.UtcNow.AddMinutes(_authOptions.AccessTokenLifetimeMinutes),
            Customer = new DDD.Application.Contracts.Auth.CustomerDto
            {
                Id = customer.Id,
                Email = customer.Email,
                FullName = customer.FullName,
                PhoneNumber = customer.PhoneNumber,
                AvatarUrl = customer.AvatarUrl,
                EmailVerified = customer.EmailVerified
            }
        };
    }

    /// <summary>
    /// Register a new customer account (for mobile app users).
    /// Triggers real-time notification to all connected admin web clients.
    /// </summary>
    public async Task<LoginResponse> RegisterAsync(string email, string password, string fullName, string? phoneNumber)
    {
        var existing = await _customerRepository.GetByEmailAsync(email);
        if (existing != null)
            throw new InvalidOperationException("Email already registered");

        var customer = new Domain.Entities.Customer
        {
            Email = email,
            PasswordHash = _passwordHasher.Hash(password),
            FullName = fullName,
            PhoneNumber = phoneNumber,
            IsActive = true,
            CreatedAt = DateTime.UtcNow
        };

        await _customerRepository.AddAsync(customer);

        // Fire-and-forget: push notification to admin web clients
        _ = Task.Run(async () =>
        {
            try
            {
                await _notificationService.NotifyNewUserRegisteredAsync(new NewUserRegisteredEvent(
                    UserId: customer.Id,
                    FullName: customer.FullName,
                    Email: customer.Email,
                    CreatedAt: customer.CreatedAt
                ));
            }
            catch (Exception)
            {
                // Logged by NotificationService internally
            }
        });

        return new LoginResponse
        {
            AccessToken = "",
            RefreshToken = "",
            ExpiresAt = DateTime.UtcNow.AddHours(1),
            Customer = new DDD.Application.Contracts.Auth.CustomerDto
            {
                Id = customer.Id,
                Email = customer.Email,
                FullName = customer.FullName
            }
        };
    }

    /// <summary>
    /// Register a new admin account (for webadmin).
    /// If no roleId is provided, admin will be created without a role (can be assigned later)
    /// </summary>
    public async Task<LoginResponse> AdminRegisterAsync(string email, string password, string fullName, string? phoneNumber, Guid? roleId)
    {
        // Open only for the very first admin; after that it takes an admin to create an admin.
        var existingAdmins = await _adminRepository.GetAllAsync(page: 1, pageSize: 1);
        if (existingAdmins.Total > 0 && !_currentUser.IsAdmin)
            throw new ForbiddenAccessException("Only an existing admin can create new admin accounts.");

        // Check if email already exists in admins
        var existingAdmin = await _adminRepository.GetByEmailAsync(email);
        if (existingAdmin != null)
            throw new InvalidOperationException("Email already registered as admin");

        // Also check if email exists in customers (optional - you may want to prevent same email across tables)
        var existingCustomer = await _customerRepository.GetByEmailAsync(email);
        if (existingCustomer != null)
            throw new InvalidOperationException("Email already registered as customer");

        // Validate role exists if provided
        Guid? validatedRoleId = null;
        if (roleId.HasValue && roleId.Value != Guid.Empty)
        {
            var role = await _roleRepository.GetByIdAsync(roleId.Value);
            if (role != null)
            {
                validatedRoleId = roleId;
            }
        }

        var admin = new Domain.Entities.Admin
        {
            Email = email,
            PasswordHash = _passwordHasher.Hash(password),
            FullName = fullName,
            PhoneNumber = phoneNumber,
            RoleId = validatedRoleId,
            IsActive = true,
            CreatedAt = DateTime.UtcNow
        };

        await _adminRepository.AddAsync(admin);

        return new LoginResponse
        {
            AccessToken = "",
            RefreshToken = "",
            ExpiresAt = DateTime.UtcNow.AddHours(1),
            Admin = new DDD.Application.Contracts.Auth.AdminDto
            {
                Id = admin.Id,
                Email = admin.Email,
                FullName = admin.FullName,
                PhoneNumber = admin.PhoneNumber,
                RoleId = admin.RoleId
            }
        };
    }

    public async Task<LoginResponse> RefreshTokenAsync(string refreshToken)
    {
        var token = await _refreshTokenRepository.GetByTokenAsync(refreshToken);
        if (token == null || token.ExpiresAt < DateTime.UtcNow || token.RevokedAt != null)
            throw new InvalidOperationException("Invalid refresh token");

        var customer = await _customerRepository.GetByIdAsync(token.CustomerId)
            ?? throw new InvalidOperationException("Invalid refresh token");

        // Rotate: the presented token is burned and replaced.
        token.RevokedAt = DateTime.UtcNow;
        await _refreshTokenRepository.UpdateAsync(token);

        var newRefreshToken = await IssueRefreshTokenAsync(customer.Id);

        var accessToken = _jwtService.GenerateToken(
            userId: customer.Id,
            email: customer.Email,
            role: "Customer",
            customerId: customer.Id
        );

        return new LoginResponse
        {
            AccessToken = accessToken,
            RefreshToken = newRefreshToken.Token,
            ExpiresAt = DateTime.UtcNow.AddMinutes(_authOptions.AccessTokenLifetimeMinutes)
        };
    }

    /// <summary>
    /// Phát hành vé đặt lại mật khẩu và gửi mail. Luôn trả về bình thường kể cả khi
    /// email không tồn tại — nếu không, endpoint này thành công cụ dò xem ai đã đăng ký.
    /// </summary>
    public async Task ForgotPasswordAsync(string email)
    {
        var normalizedEmail = email.Trim();

        var admin = await _adminRepository.GetByEmailAsync(normalizedEmail);
        var customer = admin == null ? await _customerRepository.GetByEmailAsync(normalizedEmail) : null;

        if (admin == null && customer == null)
            return;

        var now = DateTime.UtcNow;

        // Mỗi lần yêu cầu mới thì vé cũ hết giá trị
        await _passwordResetTokenRepository.InvalidateActiveTokensAsync(normalizedEmail, now);

        var rawToken = GenerateUrlSafeToken();

        await _passwordResetTokenRepository.AddAsync(new Domain.Entities.PasswordResetToken
        {
            Email = normalizedEmail,
            TokenHash = HashToken(rawToken),
            ExpiresAt = now.AddMinutes(_authOptions.PasswordResetTokenLifetimeMinutes),
            CreatedAt = now
        });

        var separator = _authOptions.ResetPasswordUrl.Contains('?') ? "&" : "?";
        var resetLink = $"{_authOptions.ResetPasswordUrl}{separator}token={Uri.EscapeDataString(rawToken)}";

        await _emailService.SendPasswordResetEmailAsync(normalizedEmail, resetLink);
    }

    /// <summary>Đổi mật khẩu bằng vé còn hiệu lực. Vé dùng xong bị đánh dấu đã dùng.</summary>
    public async Task ResetPasswordAsync(string token, string newPassword)
    {
        if (string.IsNullOrWhiteSpace(newPassword) || newPassword.Length < 6)
            throw new ArgumentException("Mật khẩu mới phải có ít nhất 6 ký tự.", nameof(newPassword));

        var resetToken = await _passwordResetTokenRepository.GetByTokenHashAsync(HashToken(token));

        var now = DateTime.UtcNow;
        if (resetToken == null || !resetToken.IsUsable(now))
            throw new InvalidOperationException("Liên kết đặt lại mật khẩu không hợp lệ hoặc đã hết hạn.");

        var passwordHash = _passwordHasher.Hash(newPassword);

        var admin = await _adminRepository.GetByEmailAsync(resetToken.Email);
        if (admin != null)
        {
            admin.PasswordHash = passwordHash;
            await _adminRepository.UpdateAsync(admin);
        }
        else
        {
            var customer = await _customerRepository.GetByEmailAsync(resetToken.Email)
                ?? throw new InvalidOperationException("Liên kết đặt lại mật khẩu không hợp lệ hoặc đã hết hạn.");

            customer.PasswordHash = passwordHash;
            await _customerRepository.UpdateAsync(customer);

            // Mật khẩu đã đổi thì các phiên cũ phải chết theo
            await _refreshTokenRepository.DeleteByCustomerIdAsync(customer.Id);
        }

        resetToken.UsedAt = now;
        await _passwordResetTokenRepository.UpdateAsync(resetToken);
    }

    private static string GenerateUrlSafeToken()
        => Convert.ToBase64String(RandomNumberGenerator.GetBytes(32))
            .Replace("+", "-").Replace("/", "_").TrimEnd('=');

    private static string HashToken(string rawToken)
        => Convert.ToHexString(SHA256.HashData(System.Text.Encoding.UTF8.GetBytes(rawToken)));

    private async Task<Domain.Entities.RefreshToken> IssueRefreshTokenAsync(Guid customerId)
    {
        var refreshToken = new Domain.Entities.RefreshToken
        {
            CustomerId = customerId,
            Token = Convert.ToBase64String(RandomNumberGenerator.GetBytes(32)),
            ExpiresAt = DateTime.UtcNow.AddDays(_authOptions.RefreshTokenLifetimeDays)
        };

        await _refreshTokenRepository.AddAsync(refreshToken);
        return refreshToken;
    }
}