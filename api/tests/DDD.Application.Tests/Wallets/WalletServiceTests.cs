using DDD.Abstractions;
using DDD.Common;
using DDD.Exceptions;
using DDD.Transactions;
using DDD.Wallets;
using NSubstitute;

namespace DDD.Application.Tests.Wallets;

/// <summary>
/// The guard runs inside the service, so these tests exercise the real ResourceGuard
/// rather than a mock — the point is that a service call cannot skip the ownership check.
/// </summary>
public class WalletServiceTests
{
    private static readonly Guid CustomerId = Guid.Parse("11111111-1111-1111-1111-111111111111");
    private static readonly Guid OtherCustomerId = Guid.Parse("22222222-2222-2222-2222-222222222222");

    private readonly IWalletRepository _wallets = Substitute.For<IWalletRepository>();
    private readonly ITransactionRepository _transactions = Substitute.For<ITransactionRepository>();
    private readonly ICurrentUser _currentUser = Substitute.For<ICurrentUser>();

    public WalletServiceTests()
    {
        _currentUser.IsAuthenticated.Returns(true);
        _currentUser.IsAdmin.Returns(false);
        _currentUser.CustomerId.Returns(CustomerId);
    }

    private WalletService CreateService() =>
        new(_wallets, _transactions, new ResourceGuard(_currentUser, _wallets));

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
        _wallets.GetByIdAsync(walletId).Returns(new Wallet { Id = walletId, CustomerId = OtherCustomerId });

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().GetByIdAsync(walletId));
    }

    [Fact]
    public async Task Balance_adds_the_transactions_to_the_initial_balance()
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new Wallet
        {
            Id = walletId,
            CustomerId = CustomerId,
            Name = "Ví chính",
            InitialBalance = 1_000_000m
        });
        _transactions.GetNetAmountByWalletIdAsync(walletId).Returns(250_000m);

        var wallet = await CreateService().GetByIdAsync(walletId);

        Assert.NotNull(wallet);
        Assert.Equal(1_000_000m, wallet!.InitialBalance);
        Assert.Equal(1_250_000m, wallet.Balance);
    }

    [Fact]
    public async Task A_wallet_with_no_transactions_still_shows_its_initial_balance()
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new Wallet
        {
            Id = walletId,
            CustomerId = CustomerId,
            InitialBalance = 5_000_000m
        });
        _transactions.GetNetAmountByWalletIdAsync(walletId).Returns(0m);

        var wallet = await CreateService().GetByIdAsync(walletId);

        Assert.Equal(5_000_000m, wallet!.Balance);
    }

    [Fact]
    public async Task Create_keeps_the_initial_balance_the_customer_entered()
    {
        var request = new CreateWalletRequest { Name = "Ví chính", WalletType = 1, InitialBalance = 2_000_000 };

        var wallet = await CreateService().CreateAsync(CustomerId, request);

        Assert.Equal(2_000_000m, wallet.InitialBalance);
        Assert.Equal(2_000_000m, wallet.Balance);
        await _wallets.Received(1).AddAsync(
            Arg.Is<Wallet>(w => w.CustomerId == CustomerId && w.InitialBalance == 2_000_000m));
    }

    [Fact]
    public async Task Create_refuses_to_create_a_wallet_for_another_customer()
    {
        var request = new CreateWalletRequest { Name = "Ví lạ", WalletType = 1 };

        await Assert.ThrowsAsync<ForbiddenAccessException>(
            () => CreateService().CreateAsync(OtherCustomerId, request));

        await _wallets.DidNotReceive().AddAsync(Arg.Any<Wallet>());
    }

    [Fact]
    public async Task Create_rejects_an_unknown_wallet_type()
    {
        var request = new CreateWalletRequest { Name = "Ví lạ", WalletType = 99 };

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateAsync(CustomerId, request));

        await _wallets.DidNotReceive().AddAsync(Arg.Any<Wallet>());
    }

    [Fact]
    public async Task Delete_refuses_a_wallet_owned_by_someone_else()
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new Wallet { Id = walletId, CustomerId = OtherCustomerId });

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().DeleteAsync(walletId));

        await _wallets.DidNotReceive().DeleteAsync(Arg.Any<Guid>());
    }

    [Fact]
    public async Task Create_rejects_a_note_longer_than_500_characters()
    {
        var request = new CreateWalletRequest { Name = "Ví lạ", WalletType = 1, Note = new string('a', 501) };

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateAsync(CustomerId, request));

        await _wallets.DidNotReceive().AddAsync(Arg.Any<Wallet>());
    }

    [Fact]
    public async Task Update_with_an_empty_string_clears_the_note()
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new Wallet
        {
            Id = walletId,
            CustomerId = CustomerId,
            Note = "Ví để dành đi du lịch"
        });
        _transactions.GetNetAmountByWalletIdAsync(walletId).Returns(0m);

        // Null nghĩa là không đổi (quy ước chung của các trường Update*), nên phải gửi
        // chuỗi rỗng mới xoá được ghi chú — đây là chỗ dễ nhầm nhất khi thêm trường mới.
        var wallet = await CreateService().UpdateAsync(walletId, new UpdateWalletRequest { Note = "" });

        Assert.Equal("", wallet.Note);
    }

    [Fact]
    public async Task Update_with_null_note_leaves_the_existing_note_untouched()
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new Wallet
        {
            Id = walletId,
            CustomerId = CustomerId,
            Note = "Ví để dành đi du lịch"
        });
        _transactions.GetNetAmountByWalletIdAsync(walletId).Returns(0m);

        var wallet = await CreateService().UpdateAsync(walletId, new UpdateWalletRequest { Name = "Đổi tên" });

        Assert.Equal("Ví để dành đi du lịch", wallet.Note);
    }

    [Fact]
    public async Task Admins_may_read_any_customers_wallets()
    {
        _currentUser.IsAdmin.Returns(true);
        _currentUser.CustomerId.Returns((Guid?)null);
        _wallets.GetByCustomerIdAsync(OtherCustomerId).Returns(new List<Wallet>());

        var wallets = await CreateService().GetByCustomerIdAsync(OtherCustomerId);

        Assert.Empty(wallets);
        await _wallets.Received(1).GetByCustomerIdAsync(OtherCustomerId);
    }
}
