using DDD.Abstractions.Infrastructure;
using DDD.Abstractions;
using DDD.AdminUsers;
using DDD.Auth;
using DDD.Common;
using DDD.Customers;
using DDD.Devices;
using DDD.Exceptions;
using DDD.Notifications;
using DDD.Roles;
using NSubstitute;

namespace DDD.Application.Tests.Auth;

public class AuthServiceTests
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
    private readonly IEmailCodeService _emailCodes = Substitute.For<IEmailCodeService>();
    private readonly AuthOptions _options = new()
    {
        AccessTokenLifetimeMinutes = 60,
        RefreshTokenLifetimeDays = 7,
        PasswordResetTokenLifetimeMinutes = 60,
        ResetPasswordUrl = "http://localhost:3000/reset-password"
    };

    private AuthService CreateService() => new(
        _customers, _admins, _roles, _refreshTokens, _passwordHasher, _jwtService, _notifications, _options,
        _currentUser, _resetTokens, _emailService, _devices, _googleAuthVerifier, _customerService, _emailCodes);

    private static DeviceRegistrationDto TestDevice => new()
    {
        DeviceId = "device-1",
        DeviceName = "Android 13",
        Platform = "android"
    };

    private static LoginRequest LoginOf(string email, string password) => new()
    {
        Email = email,
        Password = password,
        Device = TestDevice
    };

    private Customer ArrangeCustomer(string email = "user@test.local")
    {
        var customer = new Customer { Id = Guid.NewGuid(), Email = email, PasswordHash = "hash", FullName = "User" };
        _admins.GetByEmailAsync(email).Returns((Admin?)null);
        _customers.GetByEmailAsync(email).Returns(customer);
        _customers.GetByIdAsync(customer.Id).Returns(customer);
        return customer;
    }

    [Fact]
    public async Task Login_rejects_a_wrong_password()
    {
        var customer = ArrangeCustomer();
        _passwordHasher.Verify("wrong", customer.PasswordHash).Returns(false);

        await Assert.ThrowsAsync<InvalidCredentialsException>(
            () => CreateService().LoginAsync(LoginOf(customer.Email, "wrong")));
    }

    [Fact]
    public async Task Login_rejects_a_locked_customer_only_after_the_password_is_right()
    {
        var customer = ArrangeCustomer();
        customer.IsActive = false;
        _passwordHasher.Verify("right", customer.PasswordHash).Returns(true);

        await Assert.ThrowsAsync<ForbiddenAccessException>(
            () => CreateService().LoginAsync(LoginOf(customer.Email, "right")));
        await Assert.ThrowsAsync<InvalidCredentialsException>(
            () => CreateService().LoginAsync(LoginOf(customer.Email, "wrong")));
        await _refreshTokens.DidNotReceive().AddAsync(Arg.Any<RefreshToken>());
    }

    [Fact]
    public async Task Login_rejects_a_locked_admin()
    {
        var admin = new Admin { Id = Guid.NewGuid(), Email = "admin@test.local", PasswordHash = "hash", IsActive = false };
        _admins.GetByEmailAsync(admin.Email).Returns(admin);
        _passwordHasher.Verify("right", admin.PasswordHash).Returns(true);

        await Assert.ThrowsAsync<ForbiddenAccessException>(
            () => CreateService().LoginAsync(LoginOf(admin.Email, "right")));
    }

    [Fact]
    public async Task Login_signs_the_token_with_the_customer_guid_not_a_hash_code()
    {
        var customer = ArrangeCustomer();
        _passwordHasher.Verify("right", customer.PasswordHash).Returns(true);
        _jwtService.GenerateToken(Arg.Any<Guid>(), Arg.Any<string>(), Arg.Any<string>(), Arg.Any<Guid?>())
            .Returns("access-token");

        await CreateService().LoginAsync(LoginOf(customer.Email, "right"));

        _jwtService.Received(1).GenerateToken(customer.Id, customer.Email, "Customer", customer.Id);
    }

    [Fact]
    public async Task Login_issues_a_persisted_refresh_token()
    {
        var customer = ArrangeCustomer();
        _passwordHasher.Verify("right", customer.PasswordHash).Returns(true);

        var response = await CreateService().LoginAsync(LoginOf(customer.Email, "right"));

        Assert.False(string.IsNullOrWhiteSpace(response.RefreshToken));
        await _refreshTokens.Received(1).AddAsync(Arg.Is<RefreshToken>(t => t.CustomerId == customer.Id));
    }

    /// <summary>
    /// Chuỗi token thật chỉ tồn tại ở response; DB chỉ giữ hash. Lộ bảng RefreshTokens
    /// thì không đổi được lấy access token.
    /// </summary>
    [Fact]
    public async Task The_raw_refresh_token_is_never_stored()
    {
        var customer = ArrangeCustomer();
        _passwordHasher.Verify("right", customer.PasswordHash).Returns(true);

        RefreshToken? saved = null;
        await _refreshTokens.AddAsync(Arg.Do<RefreshToken>(t => saved = t));

        var response = await CreateService().LoginAsync(LoginOf(customer.Email, "right"));

        Assert.NotNull(saved);
        Assert.NotEqual(response.RefreshToken, saved!.TokenHash);
        Assert.Equal(HashOf(response.RefreshToken), saved.TokenHash);
    }

    private static string HashOf(string raw)
        => Convert.ToHexString(System.Security.Cryptography.SHA256.HashData(
            System.Text.Encoding.UTF8.GetBytes(raw)));

    [Fact]
    public async Task Refresh_returns_a_new_access_token_and_rotates_the_refresh_token()
    {
        var customer = ArrangeCustomer();
        var stored = new RefreshToken
        {
            CustomerId = customer.Id,
            TokenHash = HashOf("old-refresh"),
            ExpiresAt = DateTime.UtcNow.AddDays(1)
        };
        _refreshTokens.GetByTokenHashAsync(HashOf("old-refresh")).Returns(stored);
        _jwtService.GenerateToken(Arg.Any<Guid>(), Arg.Any<string>(), Arg.Any<string>(), Arg.Any<Guid?>())
            .Returns("new-access-token");

        var response = await CreateService().RefreshTokenAsync("old-refresh");

        Assert.Equal("new-access-token", response.AccessToken);
        Assert.NotEqual("old-refresh", response.RefreshToken);
        Assert.NotNull(stored.RevokedAt);
    }

    [Fact]
    public async Task Refresh_rejects_an_already_revoked_token()
    {
        _refreshTokens.GetByTokenHashAsync(HashOf("burned")).Returns(new RefreshToken
        {
            CustomerId = Guid.NewGuid(),
            TokenHash = HashOf("burned"),
            ExpiresAt = DateTime.UtcNow.AddDays(1),
            RevokedAt = DateTime.UtcNow.AddMinutes(-1)
        });

        await Assert.ThrowsAsync<InvalidCredentialsException>(
            () => CreateService().RefreshTokenAsync("burned"));
    }

    [Fact]
    public async Task Refresh_rejects_an_expired_token()
    {
        _refreshTokens.GetByTokenHashAsync(HashOf("stale")).Returns(new RefreshToken
        {
            CustomerId = Guid.NewGuid(),
            TokenHash = HashOf("stale"),
            ExpiresAt = DateTime.UtcNow.AddDays(-1)
        });

        await Assert.ThrowsAsync<InvalidCredentialsException>(
            () => CreateService().RefreshTokenAsync("stale"));
    }

    /// <summary>
    /// Đăng ký xong là dùng được ngay. Trả token rỗng thì app gọi API tiếp theo sẽ nhận 401.
    /// </summary>
    [Fact]
    public async Task Register_returns_a_usable_token_pair()
    {
        _customers.GetByEmailAsync("new@test.local").Returns((Customer?)null);
        _jwtService.GenerateToken(Arg.Any<Guid>(), Arg.Any<string>(), Arg.Any<string>(), Arg.Any<Guid?>())
            .Returns("access-token");

        var response = await CreateService()
            .RegisterAsync(new RegisterRequest { Email = "new@test.local", Password = "Test@12345", FullName = "New User", PhoneNumber = null, Device = TestDevice });

        Assert.Equal("access-token", response.AccessToken);
        Assert.False(string.IsNullOrWhiteSpace(response.RefreshToken));
        await _refreshTokens.Received(1).AddAsync(Arg.Any<RefreshToken>());
    }

    private static RegisterRequest RegisterOf(string email) => new()
    {
        Email = email, Password = "Test@12345", FullName = "New User", Code = "123456", Device = TestDevice
    };

    [Theory]
    [InlineData("12345", "New User")]
    [InlineData("Test@12345", "  ")]
    public async Task Đăng_ký_mật_khẩu_ngắn_hoặc_thiếu_tên_thì_bị_từ_chối(string password, string fullName)
    {
        var request = RegisterOf("new@test.local");
        request.Password = password;
        request.FullName = fullName;

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().RegisterAsync(request));
        await _customers.DidNotReceive().AddAsync(Arg.Any<Customer>());
    }

    [Fact]
    public async Task Đăng_ký_đúng_mã_thì_tạo_tài_khoản_đã_xác_minh_và_bỏ_mã()
    {
        _customers.GetByEmailAsync("new@test.local").Returns((Customer?)null);
        Customer? saved = null;
        await _customers.AddAsync(Arg.Do<Customer>(c => saved = c));

        await CreateService().RegisterAsync(RegisterOf(" new@test.local "));

        Assert.Equal("new@test.local", saved!.Email);
        Assert.True(saved.EmailVerified);
        await _emailCodes.Received(1).EnsureCorrectAsync("new@test.local", "123456");
        await _emailCodes.Received(1).ForgetAsync("new@test.local");
    }

    [Fact]
    public async Task Đăng_ký_sai_mã_thì_không_tạo_gì_cả()
    {
        _customers.GetByEmailAsync("new@test.local").Returns((Customer?)null);
        _emailCodes.EnsureCorrectAsync(Arg.Any<string>(), Arg.Any<string?>())
            .Returns(Task.FromException(new ArgumentException("Mã không đúng.")));

        await Assert.ThrowsAsync<ArgumentException>(
            () => CreateService().RegisterAsync(RegisterOf("new@test.local")));

        await _customers.DidNotReceive().AddAsync(Arg.Any<Customer>());
        await _emailCodes.DidNotReceive().ForgetAsync(Arg.Any<string>());
    }

    [Fact]
    public async Task Xin_mã_đăng_ký_bằng_email_hỏng_hoặc_đã_có_tài_khoản_thì_không_gửi_thư()
    {
        var existing = ArrangeCustomer();

        await Assert.ThrowsAsync<InvalidOperationException>(() => CreateService()
            .SendRegistrationCodeAsync(new SendRegistrationCodeRequest { Email = existing.Email }));
        foreach (var bad in new[] { "", "khong-phai-email", "lan@localhost", "Lan <lan@test.local>" })
            await Assert.ThrowsAsync<ArgumentException>(() => CreateService()
                .SendRegistrationCodeAsync(new SendRegistrationCodeRequest { Email = bad }));

        await _emailCodes.DidNotReceive().SendAsync(Arg.Any<string>());
    }

    [Fact]
    public async Task Register_signs_the_token_as_a_customer_token()
    {
        _customers.GetByEmailAsync("new@test.local").Returns((Customer?)null);

        Customer? saved = null;
        await _customers.AddAsync(Arg.Do<Customer>(c => saved = c));

        await CreateService().RegisterAsync(new RegisterRequest { Email = "new@test.local", Password = "Test@12345", FullName = "New User", PhoneNumber = null, Device = TestDevice });

        Assert.NotNull(saved);
        _jwtService.Received(1).GenerateToken(saved!.Id, "new@test.local", "Customer", saved.Id);
    }

    [Fact]
    public async Task AdminRegister_is_open_while_no_admin_exists()
    {
        _admins.GetAllAsync(1, 1).Returns(new PaginatedResult<Admin> { Total = 0 });
        _admins.GetByEmailAsync("first@test.local").Returns((Admin?)null);
        _customers.GetByEmailAsync("first@test.local").Returns((Customer?)null);
        _currentUser.IsAdmin.Returns(false);

        var response = await CreateService()
            .AdminRegisterAsync("first@test.local", "pw", "First Admin", null, null);

        Assert.NotNull(response.Admin);
        await _admins.Received(1).AddAsync(Arg.Any<Admin>());
    }

    [Fact]
    public async Task AdminRegister_is_closed_to_anonymous_once_an_admin_exists()
    {
        _admins.GetAllAsync(1, 1).Returns(new PaginatedResult<Admin> { Total = 1 });
        _currentUser.IsAdmin.Returns(false);

        await Assert.ThrowsAsync<ForbiddenAccessException>(
            () => CreateService().AdminRegisterAsync("second@test.local", "pw", "Second Admin", null, null));

        await _admins.DidNotReceive().AddAsync(Arg.Any<Admin>());
    }

    [Fact]
    public async Task AdminRegister_still_works_for_a_signed_in_admin()
    {
        _admins.GetAllAsync(1, 1).Returns(new PaginatedResult<Admin> { Total = 3 });
        _admins.GetByEmailAsync("third@test.local").Returns((Admin?)null);
        _customers.GetByEmailAsync("third@test.local").Returns((Customer?)null);
        _currentUser.IsAdmin.Returns(true);

        await CreateService().AdminRegisterAsync("third@test.local", "pw", "Third Admin", null, null);

        await _admins.Received(1).AddAsync(Arg.Any<Admin>());
    }

    private static GoogleLoginRequest GoogleLoginOf(string idToken = "id-token") => new()
    {
        IdToken = idToken,
        Device = TestDevice
    };

    [Fact]
    public async Task GoogleLogin_creates_a_new_customer_when_the_email_has_never_signed_in()
    {
        _googleAuthVerifier.VerifyAsync("id-token", Arg.Any<CancellationToken>())
            .Returns(new GoogleAuthPayload("google-sub-1", "new@test.local", true, "New Person"));
        _customers.GetByEmailAsync("new@test.local").Returns((Customer?)null);

        Customer? saved = null;
        await _customers.AddAsync(Arg.Do<Customer>(c => saved = c));

        var response = await CreateService().GoogleLoginAsync(GoogleLoginOf());

        Assert.NotNull(saved);
        Assert.Equal("new@test.local", saved!.Email);
        Assert.Equal("New Person", saved.FullName);
        Assert.True(saved.EmailVerified);
        Assert.NotNull(response.Customer);
    }

    [Fact]
    public async Task GoogleLogin_signs_into_the_existing_customer_with_the_same_email()
    {
        var customer = ArrangeCustomer("existing@test.local");
        _googleAuthVerifier.VerifyAsync("id-token", Arg.Any<CancellationToken>())
            .Returns(new GoogleAuthPayload("google-sub-2", customer.Email, true, "Existing"));

        await CreateService().GoogleLoginAsync(GoogleLoginOf());

        await _customers.DidNotReceive().AddAsync(Arg.Any<Customer>());
        _jwtService.Received(1).GenerateToken(customer.Id, customer.Email, "Customer", customer.Id);
    }

    /// <summary>
    /// Kẻ khác đăng ký trước bằng email của người này: Google vào được thì mật khẩu và phiên
    /// của kẻ đó phải chết. Tài khoản đã xác minh thì giữ nguyên cả hai.
    /// </summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public async Task GoogleLogin_locks_out_whoever_registered_without_proving_the_email(bool verified)
    {
        var customer = ArrangeCustomer("existing@test.local");
        customer.EmailVerified = verified;
        var oldHash = customer.PasswordHash;
        _passwordHasher.Hash(Arg.Any<string>()).Returns("random-hash");
        _googleAuthVerifier.VerifyAsync("id-token", Arg.Any<CancellationToken>())
            .Returns(new GoogleAuthPayload("google-sub-5", customer.Email, true, "Existing"));

        await CreateService().GoogleLoginAsync(GoogleLoginOf());

        Assert.True(customer.EmailVerified);
        Assert.Equal(verified ? oldHash : "random-hash", customer.PasswordHash);
        await _refreshTokens.Received(verified ? 0 : 1).DeleteByCustomerIdAsync(customer.Id);
    }

    [Fact]
    public async Task GoogleLogin_rejects_an_email_google_has_not_verified()
    {
        _googleAuthVerifier.VerifyAsync("id-token", Arg.Any<CancellationToken>())
            .Returns(new GoogleAuthPayload("google-sub-3", "unverified@test.local", false, "Nobody"));

        await Assert.ThrowsAsync<InvalidCredentialsException>(
            () => CreateService().GoogleLoginAsync(GoogleLoginOf()));

        await _customers.DidNotReceive().AddAsync(Arg.Any<Customer>());
    }

    [Fact]
    public async Task GoogleLogin_rejects_a_deactivated_existing_account()
    {
        var customer = ArrangeCustomer("locked@test.local");
        customer.IsActive = false;
        _googleAuthVerifier.VerifyAsync("id-token", Arg.Any<CancellationToken>())
            .Returns(new GoogleAuthPayload("google-sub-4", customer.Email, true, "Locked"));

        await Assert.ThrowsAsync<ForbiddenAccessException>(
            () => CreateService().GoogleLoginAsync(GoogleLoginOf()));
    }

    [Fact]
    public async Task UpdateProfile_delegates_to_the_customer_service_for_the_caller_id()
    {
        var customer = ArrangeCustomer();
        _currentUser.CustomerId.Returns(customer.Id);

        var request = new UpdateCustomerRequest { FullName = "New Name" };
        _customerService.UpdateAsync(customer.Id, request).Returns(new CustomerDto
        {
            Id = customer.Id,
            Email = customer.Email,
            FullName = "New Name"
        });

        var result = await CreateService().UpdateProfileAsync(request);

        Assert.Equal("New Name", result.Customer?.FullName);
        await _customerService.Received(1).UpdateAsync(customer.Id, request);
    }

    [Fact]
    public async Task UpdateProfile_rejects_an_admin_token()
    {
        _currentUser.CustomerId.Returns((Guid?)null);

        await Assert.ThrowsAsync<ForbiddenAccessException>(
            () => CreateService().UpdateProfileAsync(new UpdateCustomerRequest { FullName = "X" }));

        await _customerService.DidNotReceive().UpdateAsync(Arg.Any<Guid>(), Arg.Any<UpdateCustomerRequest>());
    }
}
