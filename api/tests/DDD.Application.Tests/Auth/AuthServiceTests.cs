using DDD.Application.Auth;
using DDD.Application.Contracts.Abstractions;
using DDD.Application.Contracts.Abstractions.Infrastructure;
using DDD.Application.Contracts.Auth;
using DDD.Application.Contracts.Exceptions;
using DDD.Application.Contracts.Notification;
using DDD.Domain.Interfaces.Repositories;
using NSubstitute;
using AdminEntity = DDD.Domain.Entities.Admin;
using CustomerEntity = DDD.Domain.Entities.Customer;
using RefreshTokenEntity = DDD.Domain.Entities.RefreshToken;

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
    private readonly AuthOptions _options = new()
    {
        AccessTokenLifetimeMinutes = 60,
        RefreshTokenLifetimeDays = 7,
        PasswordResetTokenLifetimeMinutes = 60,
        ResetPasswordUrl = "http://localhost:3000/reset-password"
    };

    private AuthService CreateService() => new(
        _customers, _admins, _roles, _refreshTokens, _passwordHasher, _jwtService, _notifications, _options,
        _currentUser, _resetTokens, _emailService);

    private CustomerEntity ArrangeCustomer(string email = "user@test.local")
    {
        var customer = new CustomerEntity { Id = Guid.NewGuid(), Email = email, PasswordHash = "hash", FullName = "User" };
        _admins.GetByEmailAsync(email).Returns((AdminEntity?)null);
        _customers.GetByEmailAsync(email).Returns(customer);
        _customers.GetByIdAsync(customer.Id).Returns(customer);
        return customer;
    }

    [Fact]
    public async Task Login_rejects_a_wrong_password()
    {
        var customer = ArrangeCustomer();
        _passwordHasher.Verify("wrong", customer.PasswordHash).Returns(false);

        await Assert.ThrowsAsync<InvalidOperationException>(
            () => CreateService().LoginAsync(customer.Email, "wrong"));
    }

    [Fact]
    public async Task Login_signs_the_token_with_the_customer_guid_not_a_hash_code()
    {
        var customer = ArrangeCustomer();
        _passwordHasher.Verify("right", customer.PasswordHash).Returns(true);
        _jwtService.GenerateToken(Arg.Any<Guid>(), Arg.Any<string>(), Arg.Any<string>(), Arg.Any<Guid?>())
            .Returns("access-token");

        await CreateService().LoginAsync(customer.Email, "right");

        _jwtService.Received(1).GenerateToken(customer.Id, customer.Email, "Customer", customer.Id);
    }

    [Fact]
    public async Task Login_issues_a_persisted_refresh_token()
    {
        var customer = ArrangeCustomer();
        _passwordHasher.Verify("right", customer.PasswordHash).Returns(true);

        var response = await CreateService().LoginAsync(customer.Email, "right");

        Assert.False(string.IsNullOrWhiteSpace(response.RefreshToken));
        await _refreshTokens.Received(1).AddAsync(Arg.Is<RefreshTokenEntity>(t => t.CustomerId == customer.Id));
    }

    [Fact]
    public async Task Refresh_returns_a_new_access_token_and_rotates_the_refresh_token()
    {
        var customer = ArrangeCustomer();
        var stored = new RefreshTokenEntity
        {
            CustomerId = customer.Id,
            Token = "old-refresh",
            ExpiresAt = DateTime.UtcNow.AddDays(1)
        };
        _refreshTokens.GetByTokenAsync("old-refresh").Returns(stored);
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
        _refreshTokens.GetByTokenAsync("burned").Returns(new RefreshTokenEntity
        {
            CustomerId = Guid.NewGuid(),
            Token = "burned",
            ExpiresAt = DateTime.UtcNow.AddDays(1),
            RevokedAt = DateTime.UtcNow.AddMinutes(-1)
        });

        await Assert.ThrowsAsync<InvalidOperationException>(
            () => CreateService().RefreshTokenAsync("burned"));
    }

    [Fact]
    public async Task Refresh_rejects_an_expired_token()
    {
        _refreshTokens.GetByTokenAsync("stale").Returns(new RefreshTokenEntity
        {
            CustomerId = Guid.NewGuid(),
            Token = "stale",
            ExpiresAt = DateTime.UtcNow.AddDays(-1)
        });

        await Assert.ThrowsAsync<InvalidOperationException>(
            () => CreateService().RefreshTokenAsync("stale"));
    }

    [Fact]
    public async Task AdminRegister_is_open_while_no_admin_exists()
    {
        _admins.GetAllAsync(1, 1).Returns(new PaginatedResult<AdminEntity> { Total = 0 });
        _admins.GetByEmailAsync("first@test.local").Returns((AdminEntity?)null);
        _customers.GetByEmailAsync("first@test.local").Returns((CustomerEntity?)null);
        _currentUser.IsAdmin.Returns(false);

        var response = await CreateService()
            .AdminRegisterAsync("first@test.local", "pw", "First Admin", null, null);

        Assert.NotNull(response.Admin);
        await _admins.Received(1).AddAsync(Arg.Any<AdminEntity>());
    }

    [Fact]
    public async Task AdminRegister_is_closed_to_anonymous_once_an_admin_exists()
    {
        _admins.GetAllAsync(1, 1).Returns(new PaginatedResult<AdminEntity> { Total = 1 });
        _currentUser.IsAdmin.Returns(false);

        await Assert.ThrowsAsync<ForbiddenAccessException>(
            () => CreateService().AdminRegisterAsync("second@test.local", "pw", "Second Admin", null, null));

        await _admins.DidNotReceive().AddAsync(Arg.Any<AdminEntity>());
    }

    [Fact]
    public async Task AdminRegister_still_works_for_a_signed_in_admin()
    {
        _admins.GetAllAsync(1, 1).Returns(new PaginatedResult<AdminEntity> { Total = 3 });
        _admins.GetByEmailAsync("third@test.local").Returns((AdminEntity?)null);
        _customers.GetByEmailAsync("third@test.local").Returns((CustomerEntity?)null);
        _currentUser.IsAdmin.Returns(true);

        await CreateService().AdminRegisterAsync("third@test.local", "pw", "Third Admin", null, null);

        await _admins.Received(1).AddAsync(Arg.Any<AdminEntity>());
    }
}
