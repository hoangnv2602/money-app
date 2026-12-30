using DDD.Abstractions;
using DDD.Categories;
using DDD.Common;
using DDD.Exceptions;
using DDD.Transactions;
using DDD.Wallets;
using NSubstitute;

namespace DDD.Application.Tests.Transactions;

public class TransactionServiceTests
{
    private static readonly Guid CustomerId = Guid.Parse("11111111-1111-1111-1111-111111111111");
    private static readonly Guid OtherCustomerId = Guid.Parse("22222222-2222-2222-2222-222222222222");

    private readonly ITransactionRepository _transactions = Substitute.For<ITransactionRepository>();
    private readonly IWalletRepository _wallets = Substitute.For<IWalletRepository>();
    private readonly ICategoryRepository _categories = Substitute.For<ICategoryRepository>();
    private readonly ICurrentUser _currentUser = Substitute.For<ICurrentUser>();

    public TransactionServiceTests()
    {
        _currentUser.IsAuthenticated.Returns(true);
        _currentUser.IsAdmin.Returns(false);
        _currentUser.CustomerId.Returns(CustomerId);
    }

    private TransactionService CreateService() =>
        new(_transactions, _wallets, _categories, new ResourceGuard(_currentUser, _wallets));

    private Guid ArrangeWallet(Guid ownerId, string currency = "VND", string name = "Ví")
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new Wallet
        {
            Id = walletId,
            CustomerId = ownerId,
            Name = name,
            Currency = currency
        });
        return walletId;
    }

    private Guid ArrangeCategory(TransactionType type, Guid? ownerId = null)
    {
        var categoryId = Guid.NewGuid();
        _categories.GetByIdAsync(categoryId).Returns(new Category
        {
            Id = categoryId,
            CustomerId = ownerId,
            Name = "Danh mục",
            TransactionType = type
        });
        return categoryId;
    }

    [Fact]
    public async Task GetByWalletId_refuses_a_wallet_owned_by_someone_else()
    {
        var walletId = ArrangeWallet(OtherCustomerId);

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().GetByWalletIdAsync(walletId));

        await _transactions.DidNotReceive().GetByWalletIdAsync(Arg.Any<Guid>(), Arg.Any<int>(), Arg.Any<int>());
    }

    [Fact]
    public async Task GetById_refuses_a_transaction_in_another_customers_wallet()
    {
        var walletId = ArrangeWallet(OtherCustomerId);
        var transactionId = Guid.NewGuid();
        _transactions.GetByIdAsync(transactionId)
            .Returns(new Transaction { Id = transactionId, WalletId = walletId });

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().GetByIdAsync(transactionId));
    }

    [Fact]
    public async Task Create_refuses_to_write_into_another_customers_wallet()
    {
        var walletId = ArrangeWallet(OtherCustomerId);
        var request = NewExpense(walletId, ArrangeCategory(TransactionType.Expense));

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().CreateAsync(request));

        await _transactions.DidNotReceive().AddAsync(Arg.Any<Transaction>());
    }

    [Fact]
    public async Task Create_saves_a_transaction_in_our_own_wallet()
    {
        var walletId = ArrangeWallet(CustomerId);
        var request = NewExpense(walletId, ArrangeCategory(TransactionType.Expense));

        var created = await CreateService().CreateAsync(request);

        Assert.Equal(walletId, created.WalletId);
        Assert.Equal("Chi tiêu", created.TransactionTypeName);
        Assert.False(created.IsTransfer);
        await _transactions.Received(1).AddAsync(Arg.Is<Transaction>(t => t.WalletId == walletId));
    }

    [Fact]
    public async Task Create_rejects_a_negative_amount()
    {
        var walletId = ArrangeWallet(CustomerId);
        var request = NewExpense(walletId, ArrangeCategory(TransactionType.Expense));
        request.Amount = -1;

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateAsync(request));

        await _transactions.DidNotReceive().AddAsync(Arg.Any<Transaction>());
    }

    [Fact]
    public async Task Create_rejects_a_category_of_the_wrong_type()
    {
        var walletId = ArrangeWallet(CustomerId);
        // Danh mục thu nhập ("Lương") không dùng được cho một khoản chi.
        var request = NewExpense(walletId, ArrangeCategory(TransactionType.Income));

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateAsync(request));

        await _transactions.DidNotReceive().AddAsync(Arg.Any<Transaction>());
    }

    [Fact]
    public async Task Create_rejects_another_customers_private_category()
    {
        var walletId = ArrangeWallet(CustomerId);
        var request = NewExpense(walletId, ArrangeCategory(TransactionType.Expense, OtherCustomerId));

        await Assert.ThrowsAsync<KeyNotFoundException>(() => CreateService().CreateAsync(request));

        await _transactions.DidNotReceive().AddAsync(Arg.Any<Transaction>());
    }

    [Fact]
    public async Task Create_rejects_a_regular_type_without_a_category()
    {
        var walletId = ArrangeWallet(CustomerId);
        var request = NewExpense(walletId, ArrangeCategory(TransactionType.Expense));
        request.CategoryId = null;

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateAsync(request));

        await _transactions.DidNotReceive().AddAsync(Arg.Any<Transaction>());
    }

    [Fact]
    public async Task Create_saves_a_balance_adjustment_without_a_category()
    {
        var walletId = ArrangeWallet(CustomerId);
        var request = new CreateTransactionRequest
        {
            WalletId = walletId,
            CategoryId = null,
            Description = "Điều chỉnh số dư",
            Amount = 20_000,
            TransactionType = (int)TransactionType.AdjustmentIncrease,
            TransactionDate = DateTime.UtcNow
        };

        var created = await CreateService().CreateAsync(request);

        Assert.Null(created.CategoryId);
        Assert.True(created.IsAdjustment);
        Assert.False(created.IsTransfer);
        await _transactions.Received(1).AddAsync(
            Arg.Is<Transaction>(t => t.TransactionType == TransactionType.AdjustmentIncrease && t.CategoryId == null));
    }

    [Fact]
    public async Task Create_rejects_a_balance_adjustment_with_a_category()
    {
        var walletId = ArrangeWallet(CustomerId);
        var request = new CreateTransactionRequest
        {
            WalletId = walletId,
            CategoryId = ArrangeCategory(TransactionType.Expense),
            Description = "Điều chỉnh số dư",
            Amount = 20_000,
            TransactionType = (int)TransactionType.AdjustmentDecrease,
            TransactionDate = DateTime.UtcNow
        };

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateAsync(request));

        await _transactions.DidNotReceive().AddAsync(Arg.Any<Transaction>());
    }

    [Fact]
    public async Task Create_refuses_a_transfer_type_because_transfers_have_their_own_endpoint()
    {
        var walletId = ArrangeWallet(CustomerId);
        var request = NewExpense(walletId, ArrangeCategory(TransactionType.Expense));
        request.TransactionType = (int)TransactionType.TransferOut;

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateAsync(request));
    }

    [Fact]
    public async Task Transfer_writes_two_matching_legs()
    {
        var from = ArrangeWallet(CustomerId, name: "Tiền mặt");
        var to = ArrangeWallet(CustomerId, name: "Ngân hàng");

        var transfer = await CreateService().CreateTransferAsync(new CreateTransferRequest
        {
            FromWalletId = from,
            ToWalletId = to,
            Amount = 500_000,
            TransactionDate = DateTime.UtcNow
        });

        Assert.Equal(transfer.Outgoing.TransferGroupId, transfer.Incoming.TransferGroupId);
        Assert.Equal((int)TransactionType.TransferOut, transfer.Outgoing.TransactionType);
        Assert.Equal((int)TransactionType.TransferIn, transfer.Incoming.TransactionType);
        Assert.Equal(from, transfer.Outgoing.WalletId);
        Assert.Equal(to, transfer.Outgoing.CounterWalletId);
        Assert.Equal(to, transfer.Incoming.WalletId);
        Assert.Equal(from, transfer.Incoming.CounterWalletId);
        Assert.True(transfer.Outgoing.IsTransfer);

        await _transactions.Received(1).AddTransferAsync(
            Arg.Is<Transaction>(t => t.WalletId == from && t.TransactionType == TransactionType.TransferOut),
            Arg.Is<Transaction>(t => t.WalletId == to && t.TransactionType == TransactionType.TransferIn));
    }

    [Fact]
    public async Task Transfer_refuses_a_wallet_owned_by_someone_else()
    {
        var from = ArrangeWallet(CustomerId);
        var to = ArrangeWallet(OtherCustomerId);

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().CreateTransferAsync(
            new CreateTransferRequest { FromWalletId = from, ToWalletId = to, Amount = 1000 }));

        await _transactions.DidNotReceive().AddTransferAsync(
            Arg.Any<Transaction>(), Arg.Any<Transaction>());
    }

    [Fact]
    public async Task Transfer_refuses_the_same_wallet_on_both_sides()
    {
        var walletId = ArrangeWallet(CustomerId);

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateTransferAsync(
            new CreateTransferRequest { FromWalletId = walletId, ToWalletId = walletId, Amount = 1000 }));
    }

    [Fact]
    public async Task Transfer_between_currencies_requires_an_explicit_converted_amount()
    {
        var from = ArrangeWallet(CustomerId, currency: "VND");
        var to = ArrangeWallet(CustomerId, currency: "USD");

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateTransferAsync(
            new CreateTransferRequest
            {
                FromWalletId = from,
                ToWalletId = to,
                Amount = 1_000_000,
                TransactionDate = DateTime.UtcNow
            }));
    }

    [Fact]
    public async Task Transfer_uses_the_converted_amount_on_the_receiving_leg()
    {
        var from = ArrangeWallet(CustomerId, currency: "VND");
        var to = ArrangeWallet(CustomerId, currency: "USD");

        var transfer = await CreateService().CreateTransferAsync(new CreateTransferRequest
        {
            FromWalletId = from,
            ToWalletId = to,
            Amount = 1_000_000,
            ReceivedAmount = 40,
            TransactionDate = DateTime.UtcNow
        });

        Assert.Equal(1_000_000m, transfer.Outgoing.Amount);
        Assert.Equal(40m, transfer.Incoming.Amount);
    }

    [Fact]
    public async Task Update_refuses_to_touch_one_leg_of_a_transfer()
    {
        var walletId = ArrangeWallet(CustomerId);
        var transactionId = Guid.NewGuid();
        _transactions.GetByIdAsync(transactionId).Returns(new Transaction
        {
            Id = transactionId,
            WalletId = walletId,
            TransferGroupId = Guid.NewGuid(),
            TransactionType = TransactionType.TransferOut
        });

        await Assert.ThrowsAsync<InvalidOperationException>(
            () => CreateService().UpdateAsync(transactionId, new UpdateTransactionRequest { Amount = 1 }));

        await _transactions.DidNotReceive().UpdateAsync(Arg.Any<Transaction>());
    }

    [Fact]
    public async Task Delete_checks_ownership_before_deleting()
    {
        var walletId = ArrangeWallet(OtherCustomerId);
        var transactionId = Guid.NewGuid();
        _transactions.GetByIdAsync(transactionId)
            .Returns(new Transaction { Id = transactionId, WalletId = walletId });

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().DeleteAsync(transactionId));

        await _transactions.DidNotReceive().DeleteAsync(Arg.Any<Guid>());
    }

    private static CreateTransactionRequest NewExpense(Guid walletId, Guid categoryId) => new()
    {
        WalletId = walletId,
        CategoryId = categoryId,
        Description = "Ăn trưa",
        Amount = 50_000,
        TransactionType = (int)TransactionType.Expense,
        TransactionDate = DateTime.UtcNow
    };
}
