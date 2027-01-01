using DDD.Abstractions.Infrastructure;
using DDD.Abstractions;
using DDD.AdminUsers;
using DDD.Auth;
using DDD.Customers;
using DDD.Devices;
using DDD.Notifications;
using DDD.Roles;
using NSubstitute;

namespace DDD.Application.Tests.Auth;

public class PasswordResetTests
{
    private readonly ICustomerRepository _customers = Substitute.For<ICustomerRepository>();
    private readonly IAdminRepository _admins = Substitute.For<IAdminRepository>();
    private readonly IRoleRepository _roles = Substitute.For<IRoleRepository>();
    private readonly IRefreshTokenRepository _refreshTokens = Substitute.For<IRefreshTokenRepository>();
    private readonly IPasswordHasher _passwordHasher = Substitute.For<IPasswordHasher>();
    private readonly IJwtService _jwtService = Substitute.For<IJwtService>();
    private readonly INotificationService _notifications = Substitute.For<INotificationService>();
    private readonly ICurrentUser _currentUser = Substitute.For<ICurrentUser>();
    private readonly IPasswordResetTokenRepository _resetTokens = Substitute.For<IPasswordResetTokenRepository>();
    private readonly IEmailService _emailService = Substitute.For<IEmailService>();
    private readonly ICustomerDeviceService _devices = Substitute.For<ICustomerDeviceService>();
    private readonly IGoogleAuthVerifier _googleAuthVerifier = Substitute.For<IGoogleAuthVerifier>();
    private readonly ICustomerService _customerService = Substitute.For<ICustomerService>();

    private readonly AuthOptions _options = new()
    {
        PasswordResetTokenLifetimeMinutes = 60,
        ResetPasswordUrl = "http://localhost:3000/reset-password"
    };

    private AuthService CreateService() => new(
        _customers, _admins, _roles, _refreshTokens, _passwordHasher, _jwtService, _notifications, _options,
        _currentUser, _resetTokens, _emailService, _devices, _googleAuthVerifier, _customerService, Substitute.For<IEmailCodeService>());

    private static Customer Customer(string email) =>
        new() { Id = Guid.NewGuid(), Email = email, PasswordHash = "old-hash", FullName = "User" };

    [Fact]
    public async Task Forgot_password_stores_a_token_and_sends_the_link_by_email()
    {
        const string email = "user@test.local";
        _admins.GetByEmailAsync(email).Returns((Admin?)null);
        _customers.GetByEmailAsync(email).Returns(Customer(email));

        await CreateService().ForgotPasswordAsync(email);

        await _resetTokens.Received(1).AddAsync(Arg.Is<PasswordResetToken>(t =>
            t.Email == email && !string.IsNullOrWhiteSpace(t.TokenHash) && t.UsedAt == null));

        await _emailService.Received(1).SendPasswordResetEmailAsync(
            email,
            Arg.Is<string>(link => link.StartsWith("http://localhost:3000/reset-password?token=")),
            Arg.Any<int>(), Arg.Any<CancellationToken>());
    }

    [Theory]
    [InlineData(false, "http://localhost:3001/reset-password?token=")]
    [InlineData(true, "http://localhost:3000/reset-password?token=")]
    public async Task Link_đặt_lại_mật_khẩu_mở_đúng_trang_của_từng_loại_tài_khoản(bool isAdmin, string expected)
    {
        const string email = "user@test.local";
        _options.CustomerResetPasswordUrl = "http://localhost:3001/reset-password";
        _admins.GetByEmailAsync(email).Returns(isAdmin ? new Admin { Email = email } : null);
        _customers.GetByEmailAsync(email).Returns(Customer(email));

        await CreateService().ForgotPasswordAsync(email);

        await _emailService.Received(1).SendPasswordResetEmailAsync(
            email, Arg.Is<string>(link => link.StartsWith(expected)), Arg.Any<int>(), Arg.Any<CancellationToken>());
    }

    [Fact]
    public async Task Forgot_password_never_stores_the_raw_token()
    {
        const string email = "user@test.local";
        _admins.GetByEmailAsync(email).Returns((Admin?)null);
        _customers.GetByEmailAsync(email).Returns(Customer(email));

        string? emailedLink = null;
        await _emailService.SendPasswordResetEmailAsync(
            Arg.Any<string>(), Arg.Do<string>(link => emailedLink = link), Arg.Any<int>(), Arg.Any<CancellationToken>());

        PasswordResetToken? stored = null;
        _resetTokens.AddAsync(Arg.Do<PasswordResetToken>(t => stored = t))
            .Returns(call => call.Arg<PasswordResetToken>());

        await CreateService().ForgotPasswordAsync(email);

        Assert.NotNull(stored);
        Assert.NotNull(emailedLink);
        var rawToken = emailedLink!.Split("token=")[1];
        Assert.DoesNotContain(rawToken, stored!.TokenHash);
    }

    [Fact]
    public async Task Forgot_password_stays_silent_for_an_unknown_email()
    {
        _admins.GetByEmailAsync(Arg.Any<string>()).Returns((Admin?)null);
        _customers.GetByEmailAsync(Arg.Any<string>()).Returns((Customer?)null);

        await CreateService().ForgotPasswordAsync("nobody@test.local");

        await _resetTokens.DidNotReceive().AddAsync(Arg.Any<PasswordResetToken>());
        await _emailService.DidNotReceive().SendPasswordResetEmailAsync(
            Arg.Any<string>(), Arg.Any<string>(), Arg.Any<int>(), Arg.Any<CancellationToken>());
    }

    [Fact]
    public async Task Forgot_password_invalidates_tokens_issued_earlier()
    {
        const string email = "user@test.local";
        _admins.GetByEmailAsync(email).Returns((Admin?)null);
        _customers.GetByEmailAsync(email).Returns(Customer(email));

        await CreateService().ForgotPasswordAsync(email);

        await _resetTokens.Received(1).InvalidateActiveTokensAsync(
            email, AccountType.Customer, Arg.Any<DateTime>());
    }

    [Fact]
    public async Task Reset_password_updates_the_hash_and_burns_the_token()
    {
        const string email = "user@test.local";
        var customer = Customer(email);
        _admins.GetByEmailAsync(email).Returns((Admin?)null);
        _customers.GetByEmailAsync(email).Returns(customer);
        _passwordHasher.Hash("NewPassw0rd!").Returns("new-hash");

        var token = new PasswordResetToken
        {
            Email = email,
            UserType = AccountType.Customer,
            TokenHash = "irrelevant — matched by the repository stub",
            ExpiresAt = DateTime.UtcNow.AddMinutes(30)
        };
        _resetTokens.GetByTokenHashAsync(Arg.Any<string>()).Returns(token);

        await CreateService().ResetPasswordAsync("raw-token", "NewPassw0rd!");

        Assert.Equal("new-hash", customer.PasswordHash);
        Assert.True(customer.EmailVerified);
        Assert.NotNull(token.UsedAt);
        await _resetTokens.Received(1).UpdateAsync(token);
    }

    [Fact]
    public async Task Reset_password_kills_existing_sessions()
    {
        const string email = "user@test.local";
        var customer = Customer(email);
        _admins.GetByEmailAsync(email).Returns((Admin?)null);
        _customers.GetByEmailAsync(email).Returns(customer);
        _resetTokens.GetByTokenHashAsync(Arg.Any<string>()).Returns(new PasswordResetToken
        {
            Email = email,
            ExpiresAt = DateTime.UtcNow.AddMinutes(30)
        });

        await CreateService().ResetPasswordAsync("raw-token", "NewPassw0rd!");

        await _refreshTokens.Received(1).DeleteByCustomerIdAsync(customer.Id);
    }

    [Fact]
    public async Task Reset_password_rejects_a_token_that_was_already_used()
    {
        _resetTokens.GetByTokenHashAsync(Arg.Any<string>()).Returns(new PasswordResetToken
        {
            Email = "user@test.local",
            ExpiresAt = DateTime.UtcNow.AddMinutes(30),
            UsedAt = DateTime.UtcNow.AddMinutes(-5)
        });

        await Assert.ThrowsAsync<InvalidOperationException>(
            () => CreateService().ResetPasswordAsync("raw-token", "NewPassw0rd!"));
    }

    [Fact]
    public async Task Reset_password_rejects_an_expired_token()
    {
        _resetTokens.GetByTokenHashAsync(Arg.Any<string>()).Returns(new PasswordResetToken
        {
            Email = "user@test.local",
            ExpiresAt = DateTime.UtcNow.AddMinutes(-1)
        });

        await Assert.ThrowsAsync<InvalidOperationException>(
            () => CreateService().ResetPasswordAsync("raw-token", "NewPassw0rd!"));
    }

    [Fact]
    public async Task Reset_password_rejects_an_unknown_token()
    {
        _resetTokens.GetByTokenHashAsync(Arg.Any<string>()).Returns((PasswordResetToken?)null);

        await Assert.ThrowsAsync<InvalidOperationException>(
            () => CreateService().ResetPasswordAsync("made-up", "NewPassw0rd!"));
    }

    [Fact]
    public async Task Reset_password_rejects_a_password_that_is_too_short()
    {
        await Assert.ThrowsAsync<ArgumentException>(
            () => CreateService().ResetPasswordAsync("raw-token", "123"));

        await _resetTokens.DidNotReceive().GetByTokenHashAsync(Arg.Any<string>());
    }

    [Fact]
    public async Task Reset_password_also_works_for_admin_accounts()
    {
        const string email = "admin@test.local";
        var admin = new Admin { Id = Guid.NewGuid(), Email = email, PasswordHash = "old", FullName = "Admin" };
        _admins.GetByEmailAsync(email).Returns(admin);
        _passwordHasher.Hash("NewPassw0rd!").Returns("new-hash");
        _resetTokens.GetByTokenHashAsync(Arg.Any<string>()).Returns(new PasswordResetToken
        {
            Email = email,
            UserType = AccountType.Admin,
            ExpiresAt = DateTime.UtcNow.AddMinutes(30)
        });

        await CreateService().ResetPasswordAsync("raw-token", "NewPassw0rd!");

        Assert.Equal("new-hash", admin.PasswordHash);
        await _admins.Received(1).UpdateAsync(admin);
    }

    /// <summary>
    /// Cùng một email có thể tồn tại ở cả bảng Admins lẫn Customers. Vé ghi rõ nhắm tới
    /// bảng nào, nên không được đổi nhầm mật khẩu của tài khoản còn lại.
    /// </summary>
    [Fact]
    public async Task Reset_password_touches_only_the_account_type_the_ticket_was_issued_for()
    {
        const string email = "same@test.local";
        var admin = new Admin { Id = Guid.NewGuid(), Email = email, PasswordHash = "admin-old", FullName = "Admin" };
        var customer = Customer(email);
        customer.PasswordHash = "customer-old";

        _admins.GetByEmailAsync(email).Returns(admin);
        _customers.GetByEmailAsync(email).Returns(customer);
        _passwordHasher.Hash("NewPassw0rd!").Returns("new-hash");
        _resetTokens.GetByTokenHashAsync(Arg.Any<string>()).Returns(new PasswordResetToken
        {
            Email = email,
            UserType = AccountType.Customer,
            ExpiresAt = DateTime.UtcNow.AddMinutes(30)
        });

        await CreateService().ResetPasswordAsync("raw-token", "NewPassw0rd!");

        Assert.Equal("new-hash", customer.PasswordHash);
        Assert.Equal("admin-old", admin.PasswordHash);
        await _admins.DidNotReceive().UpdateAsync(Arg.Any<Admin>());
    }
}
