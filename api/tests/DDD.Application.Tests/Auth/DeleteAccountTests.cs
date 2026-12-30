using DDD.Abstractions;
using DDD.Abstractions.Infrastructure;
using DDD.AdminUsers;
using DDD.Auth;
using DDD.Customers;
using DDD.Devices;
using DDD.Exceptions;
using DDD.Notifications;
using DDD.Roles;
using NSubstitute;

namespace DDD.Application.Tests.Auth;

/// <summary>Xoá tài khoản không lấy lại được, nên phải chắc người bấm đúng là chủ.</summary>
public class DeleteAccountTests
{
    private static readonly Guid CustomerId = Guid.Parse("11111111-1111-1111-1111-111111111111");
    private const string Email = "user@test.local";

    private readonly ICustomerRepository _customers = Substitute.For<ICustomerRepository>();
    private readonly IPasswordHasher _passwordHasher = Substitute.For<IPasswordHasher>();
    private readonly ICurrentUser _currentUser = Substitute.For<ICurrentUser>();
    private readonly IGoogleAuthVerifier _google = Substitute.For<IGoogleAuthVerifier>();

    public DeleteAccountTests()
    {
        _currentUser.CustomerId.Returns(CustomerId);
        _customers.GetByIdAsync(CustomerId).Returns(new Customer
        {
            Id = CustomerId, Email = Email, PasswordHash = "hash", FullName = "User"
        });
        _passwordHasher.Verify("dung-mat-khau", "hash").Returns(true);
    }

    private AuthService CreateService() => new(
        _customers, Substitute.For<IAdminRepository>(), Substitute.For<IRoleRepository>(),
        Substitute.For<IRefreshTokenRepository>(), _passwordHasher, Substitute.For<IJwtService>(),
        Substitute.For<INotificationService>(), new AuthOptions(), _currentUser,
        Substitute.For<IPasswordResetTokenRepository>(), Substitute.For<IEmailService>(),
        Substitute.For<ICustomerDeviceService>(), _google, Substitute.For<ICustomerService>(),
        Substitute.For<IEmailCodeService>());

    private void GoogleReturns(string email, bool verified = true) =>
        _google.VerifyAsync("token", Arg.Any<CancellationToken>())
            .Returns(new GoogleAuthPayload("sub", email, verified, "User"));

    [Fact]
    public async Task The_right_password_deletes_only_the_caller()
    {
        await CreateService().DeleteAccountAsync(new DeleteAccountRequest { Password = "dung-mat-khau" });

        await _customers.Received(1).DeleteAsync(CustomerId);
    }

    [Theory]
    [InlineData("sai")]
    [InlineData("")]
    [InlineData(null)]
    public async Task A_wrong_or_missing_password_deletes_nothing(string? password)
    {
        await Assert.ThrowsAsync<ArgumentException>(() =>
            CreateService().DeleteAccountAsync(new DeleteAccountRequest { Password = password }));

        await _customers.DidNotReceive().DeleteAsync(Arg.Any<Guid>());
    }

    [Fact]
    public async Task A_google_account_confirms_with_google_instead_of_a_password()
    {
        GoogleReturns(Email.ToUpperInvariant());

        await CreateService().DeleteAccountAsync(new DeleteAccountRequest { GoogleIdToken = "token" });

        await _customers.Received(1).DeleteAsync(CustomerId);
    }

    [Theory]
    [InlineData("nguoi-khac@test.local", true)]
    [InlineData(Email, false)]
    public async Task Another_or_unverified_google_account_is_refused(string email, bool verified)
    {
        GoogleReturns(email, verified);

        await Assert.ThrowsAsync<ArgumentException>(() =>
            CreateService().DeleteAccountAsync(new DeleteAccountRequest { GoogleIdToken = "token" }));

        await _customers.DidNotReceive().DeleteAsync(Arg.Any<Guid>());
    }

    [Fact]
    public async Task An_admin_token_cannot_delete_through_this_route()
    {
        _currentUser.CustomerId.Returns((Guid?)null);

        await Assert.ThrowsAsync<ForbiddenAccessException>(() =>
            CreateService().DeleteAccountAsync(new DeleteAccountRequest { Password = "dung-mat-khau" }));
    }
}
