using DDD.Application.Common;
using DDD.Application.Contracts.Abstractions;
using DDD.Application.Contracts.Exceptions;
using DDD.Domain.Interfaces.Repositories;
using WalletEntity = DDD.Domain.Entities.Wallet;
using NSubstitute;

namespace DDD.Application.Tests.Common;

public class ResourceGuardTests
{
    private static readonly Guid CustomerId = Guid.Parse("11111111-1111-1111-1111-111111111111");
    private static readonly Guid OtherCustomerId = Guid.Parse("22222222-2222-2222-2222-222222222222");

    private readonly ICurrentUser _currentUser = Substitute.For<ICurrentUser>();
    private readonly IWalletRepository _wallets = Substitute.For<IWalletRepository>();

    private ResourceGuard CreateGuard() => new(_currentUser, _wallets);

    private void SignedInAsCustomer(Guid customerId)
    {
        _currentUser.IsAuthenticated.Returns(true);
        _currentUser.IsAdmin.Returns(false);
        _currentUser.CustomerId.Returns(customerId);
    }

    private void SignedInAsAdmin()
    {
        _currentUser.IsAuthenticated.Returns(true);
        _currentUser.IsAdmin.Returns(true);
        _currentUser.CustomerId.Returns((Guid?)null);
    }

    [Fact]
    public void EnsureCustomer_allows_the_owner()
    {
        SignedInAsCustomer(CustomerId);

        var exception = Record.Exception(() => CreateGuard().EnsureCustomer(CustomerId));

        Assert.Null(exception);
    }

    [Fact]
    public void EnsureCustomer_blocks_a_different_customer()
    {
        SignedInAsCustomer(CustomerId);

        Assert.Throws<ForbiddenAccessException>(() => CreateGuard().EnsureCustomer(OtherCustomerId));
    }

    [Fact]
    public void EnsureCustomer_lets_admins_through()
    {
        SignedInAsAdmin();

        var exception = Record.Exception(() => CreateGuard().EnsureCustomer(OtherCustomerId));

        Assert.Null(exception);
    }

    [Fact]
    public void EnsureAdmin_blocks_customers()
    {
        SignedInAsCustomer(CustomerId);

        Assert.Throws<ForbiddenAccessException>(() => CreateGuard().EnsureAdmin());
    }

    [Fact]
    public void RequireCustomerId_throws_for_admin_tokens()
    {
        SignedInAsAdmin();

        Assert.Throws<ForbiddenAccessException>(() => CreateGuard().RequireCustomerId());
    }

    [Fact]
    public void CustomerScope_is_null_for_admins_so_they_see_every_row()
    {
        SignedInAsAdmin();

        Assert.Null(CreateGuard().CustomerScope);
    }

    [Fact]
    public void CustomerScope_is_the_caller_for_customers()
    {
        SignedInAsCustomer(CustomerId);

        Assert.Equal(CustomerId, CreateGuard().CustomerScope);
    }

    [Fact]
    public async Task EnsureWalletAsync_blocks_a_wallet_owned_by_someone_else()
    {
        SignedInAsCustomer(CustomerId);
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new WalletEntity { Id = walletId, CustomerId = OtherCustomerId });

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateGuard().EnsureWalletAsync(walletId));
    }

    [Fact]
    public async Task EnsureWalletAsync_allows_the_owner()
    {
        SignedInAsCustomer(CustomerId);
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new WalletEntity { Id = walletId, CustomerId = CustomerId });

        var exception = await Record.ExceptionAsync(() => CreateGuard().EnsureWalletAsync(walletId));

        Assert.Null(exception);
    }

    [Fact]
    public async Task EnsureWalletAsync_reports_a_missing_wallet_as_not_found()
    {
        SignedInAsCustomer(CustomerId);
        _wallets.GetByIdAsync(Arg.Any<Guid>()).Returns((WalletEntity?)null);

        await Assert.ThrowsAsync<KeyNotFoundException>(() => CreateGuard().EnsureWalletAsync(Guid.NewGuid()));
    }

    [Fact]
    public async Task EnsureWalletAsync_does_not_query_the_repository_for_admins()
    {
        SignedInAsAdmin();

        await CreateGuard().EnsureWalletAsync(Guid.NewGuid());

        await _wallets.DidNotReceive().GetByIdAsync(Arg.Any<Guid>());
    }
}
