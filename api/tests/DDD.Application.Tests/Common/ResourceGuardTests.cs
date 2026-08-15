using DDD.Application.Common;
using DDD.Application.Contracts.Abstractions;
using DDD.Application.Contracts.Exceptions;
using DDD.Domain.Interfaces.Repositories;
using BookEntity = DDD.Domain.Entities.Book;
using WalletEntity = DDD.Domain.Entities.Wallet;
using NSubstitute;

namespace DDD.Application.Tests.Common;

public class ResourceGuardTests
{
    private static readonly Guid CustomerId = Guid.Parse("11111111-1111-1111-1111-111111111111");
    private static readonly Guid OtherCustomerId = Guid.Parse("22222222-2222-2222-2222-222222222222");

    private readonly ICurrentUser _currentUser = Substitute.For<ICurrentUser>();
    private readonly IBookRepository _books = Substitute.For<IBookRepository>();
    private readonly IWalletRepository _wallets = Substitute.For<IWalletRepository>();

    private ResourceGuard CreateGuard() => new(_currentUser, _books, _wallets);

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
    public async Task EnsureBookAsync_blocks_a_book_owned_by_someone_else()
    {
        SignedInAsCustomer(CustomerId);
        var bookId = Guid.NewGuid();
        _books.GetByIdAsync(bookId).Returns(new BookEntity { Id = bookId, CustomerId = OtherCustomerId });

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateGuard().EnsureBookAsync(bookId));
    }

    [Fact]
    public async Task EnsureBookAsync_allows_the_owner()
    {
        SignedInAsCustomer(CustomerId);
        var bookId = Guid.NewGuid();
        _books.GetByIdAsync(bookId).Returns(new BookEntity { Id = bookId, CustomerId = CustomerId });

        var exception = await Record.ExceptionAsync(() => CreateGuard().EnsureBookAsync(bookId));

        Assert.Null(exception);
    }

    [Fact]
    public async Task EnsureBookAsync_reports_a_missing_book_as_not_found()
    {
        SignedInAsCustomer(CustomerId);
        _books.GetByIdAsync(Arg.Any<Guid>()).Returns((BookEntity?)null);

        await Assert.ThrowsAsync<KeyNotFoundException>(() => CreateGuard().EnsureBookAsync(Guid.NewGuid()));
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
    public async Task EnsureWalletAsync_does_not_query_the_repository_for_admins()
    {
        SignedInAsAdmin();

        await CreateGuard().EnsureWalletAsync(Guid.NewGuid());

        await _wallets.DidNotReceive().GetByIdAsync(Arg.Any<Guid>());
    }
}
