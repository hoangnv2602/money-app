using DDD.Application.Common;
using DDD.Application.Contracts.Abstractions;
using DDD.Application.Contracts.Exceptions;
using DDD.Application.Contracts.Wallet;
using DDD.Application.Wallet;
using DDD.Domain.Interfaces.Repositories;
using NSubstitute;
using BookEntity = DDD.Domain.Entities.Book;
using WalletEntity = DDD.Domain.Entities.Wallet;

namespace DDD.Application.Tests.Wallet;

/// <summary>
/// The guard runs inside the service, so these tests exercise the real ResourceGuard
/// rather than a mock — the point is that a service call cannot skip the ownership check.
/// </summary>
public class WalletServiceTests
{
    private static readonly Guid CustomerId = Guid.Parse("11111111-1111-1111-1111-111111111111");
    private static readonly Guid OtherCustomerId = Guid.Parse("22222222-2222-2222-2222-222222222222");

    private readonly IWalletRepository _wallets = Substitute.For<IWalletRepository>();
    private readonly IBookTransactionRepository _transactions = Substitute.For<IBookTransactionRepository>();
    private readonly IBookRepository _books = Substitute.For<IBookRepository>();
    private readonly ICurrentUser _currentUser = Substitute.For<ICurrentUser>();

    public WalletServiceTests()
    {
        _currentUser.IsAuthenticated.Returns(true);
        _currentUser.IsAdmin.Returns(false);
        _currentUser.CustomerId.Returns(CustomerId);
    }

    private WalletService CreateService() =>
        new(_wallets, _transactions, new ResourceGuard(_currentUser, _books, _wallets));

    [Fact]
    public async Task GetByCustomerId_refuses_to_list_another_customers_wallets()
    {
        await Assert.ThrowsAsync<ForbiddenAccessException>(
            () => CreateService().GetByCustomerIdAsync(OtherCustomerId));

        await _wallets.DidNotReceive().GetByCustomerIdAsync(Arg.Any<Guid>());
    }

    [Fact]
    public async Task GetById_refuses_a_wallet_owned_by_someone_else()
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new WalletEntity { Id = walletId, CustomerId = OtherCustomerId });

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().GetByIdAsync(walletId));
    }

    [Fact]
    public async Task GetById_recalculates_the_balance_from_transactions()
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new WalletEntity
        {
            Id = walletId,
            CustomerId = CustomerId,
            Name = "Ví chính",
            Balance = 0
        });
        _transactions.GetBalanceByWalletIdAsync(walletId).Returns(250_000m);

        var wallet = await CreateService().GetByIdAsync(walletId);

        Assert.NotNull(wallet);
        Assert.Equal(250_000m, wallet!.Balance);
    }

    [Fact]
    public async Task Create_refuses_to_create_a_wallet_for_another_customer()
    {
        var request = new CreateWalletRequest { Name = "Ví lạ", WalletType = 1 };

        await Assert.ThrowsAsync<ForbiddenAccessException>(
            () => CreateService().CreateAsync(OtherCustomerId, request));

        await _wallets.DidNotReceive().AddAsync(Arg.Any<WalletEntity>());
    }

    [Fact]
    public async Task Create_stores_the_wallet_against_the_calling_customer()
    {
        var request = new CreateWalletRequest { Name = "Ví chính", WalletType = 1, InitialBalance = 100 };

        var wallet = await CreateService().CreateAsync(CustomerId, request);

        Assert.Equal(CustomerId, wallet.CustomerId);
        await _wallets.Received(1).AddAsync(Arg.Is<WalletEntity>(w => w.CustomerId == CustomerId));
    }

    [Fact]
    public async Task Delete_refuses_a_wallet_owned_by_someone_else()
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new WalletEntity { Id = walletId, CustomerId = OtherCustomerId });

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().DeleteAsync(walletId));

        await _wallets.DidNotReceive().DeleteAsync(Arg.Any<Guid>());
    }

    [Fact]
    public async Task Admins_may_read_any_customers_wallets()
    {
        _currentUser.IsAdmin.Returns(true);
        _currentUser.CustomerId.Returns((Guid?)null);
        _wallets.GetByCustomerIdAsync(OtherCustomerId).Returns(new List<WalletEntity>());

        var wallets = await CreateService().GetByCustomerIdAsync(OtherCustomerId);

        Assert.Empty(wallets);
        await _wallets.Received(1).GetByCustomerIdAsync(OtherCustomerId);
    }
}
