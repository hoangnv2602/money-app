using DDD.Application.Common;
using DDD.Application.Contracts.Abstractions;
using DDD.Application.Contracts.Exceptions;
using DDD.Application.Contracts.Transaction;
using DDD.Application.Transaction;
using DDD.Domain.Interfaces.Repositories;
using NSubstitute;
using BookEntity = DDD.Domain.Entities.Book;
using BookTransactionEntity = DDD.Domain.Entities.BookTransaction;
using WalletEntity = DDD.Domain.Entities.Wallet;

namespace DDD.Application.Tests.Transaction;

public class TransactionServiceTests
{
    private static readonly Guid CustomerId = Guid.Parse("11111111-1111-1111-1111-111111111111");
    private static readonly Guid OtherCustomerId = Guid.Parse("22222222-2222-2222-2222-222222222222");

    private readonly IBookTransactionRepository _transactions = Substitute.For<IBookTransactionRepository>();
    private readonly IBookRepository _books = Substitute.For<IBookRepository>();
    private readonly IWalletRepository _wallets = Substitute.For<IWalletRepository>();
    private readonly ICurrentUser _currentUser = Substitute.For<ICurrentUser>();

    public TransactionServiceTests()
    {
        _currentUser.IsAuthenticated.Returns(true);
        _currentUser.IsAdmin.Returns(false);
        _currentUser.CustomerId.Returns(CustomerId);
    }

    private TransactionService CreateService() =>
        new(_transactions, new ResourceGuard(_currentUser, _books, _wallets));

    private Guid ArrangeBook(Guid ownerId)
    {
        var bookId = Guid.NewGuid();
        _books.GetByIdAsync(bookId).Returns(new BookEntity { Id = bookId, CustomerId = ownerId });
        return bookId;
    }

    [Fact]
    public async Task GetByBookId_refuses_a_book_owned_by_someone_else()
    {
        var bookId = ArrangeBook(OtherCustomerId);

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().GetByBookIdAsync(bookId));

        await _transactions.DidNotReceive().GetByBookIdAsync(Arg.Any<Guid>());
    }

    [Fact]
    public async Task GetByDateRange_refuses_a_book_owned_by_someone_else()
    {
        var bookId = ArrangeBook(OtherCustomerId);

        await Assert.ThrowsAsync<ForbiddenAccessException>(
            () => CreateService().GetByDateRangeAsync(bookId, DateTime.UtcNow.AddDays(-7), DateTime.UtcNow));
    }

    [Fact]
    public async Task GetById_refuses_a_transaction_belonging_to_another_customers_book()
    {
        var bookId = ArrangeBook(OtherCustomerId);
        var transactionId = Guid.NewGuid();
        _transactions.GetByIdAsync(transactionId)
            .Returns(new BookTransactionEntity { Id = transactionId, BookId = bookId });

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().GetByIdAsync(transactionId));
    }

    [Fact]
    public async Task Create_refuses_to_write_into_another_customers_book()
    {
        var bookId = ArrangeBook(OtherCustomerId);
        var request = new CreateTransactionRequest
        {
            BookId = bookId,
            CategoryId = Guid.NewGuid(),
            Description = "Chi tiêu",
            Amount = 1000,
            TransactionType = 2,
            TransactionDate = DateTime.UtcNow
        };

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().CreateAsync(request));

        await _transactions.DidNotReceive().AddAsync(Arg.Any<BookTransactionEntity>());
    }

    [Fact]
    public async Task Create_refuses_a_wallet_owned_by_someone_else_even_when_the_book_is_ours()
    {
        var bookId = ArrangeBook(CustomerId);
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new WalletEntity { Id = walletId, CustomerId = OtherCustomerId });

        var request = new CreateTransactionRequest
        {
            BookId = bookId,
            WalletId = walletId,
            CategoryId = Guid.NewGuid(),
            Description = "Chi tiêu",
            Amount = 1000,
            TransactionType = 2,
            TransactionDate = DateTime.UtcNow
        };

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().CreateAsync(request));

        await _transactions.DidNotReceive().AddAsync(Arg.Any<BookTransactionEntity>());
    }

    [Fact]
    public async Task Create_saves_a_transaction_in_our_own_book()
    {
        var bookId = ArrangeBook(CustomerId);
        var request = new CreateTransactionRequest
        {
            BookId = bookId,
            CategoryId = Guid.NewGuid(),
            Description = "Ăn trưa",
            Amount = 50_000,
            TransactionType = 2,
            TransactionDate = DateTime.UtcNow
        };

        var created = await CreateService().CreateAsync(request);

        Assert.Equal(bookId, created.BookId);
        Assert.Equal("Chi tiêu", created.TransactionTypeName);
        await _transactions.Received(1).AddAsync(Arg.Is<BookTransactionEntity>(t => t.BookId == bookId));
    }

    [Fact]
    public async Task Delete_checks_ownership_before_deleting()
    {
        var bookId = ArrangeBook(OtherCustomerId);
        var transactionId = Guid.NewGuid();
        _transactions.GetByIdAsync(transactionId)
            .Returns(new BookTransactionEntity { Id = transactionId, BookId = bookId });

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().DeleteAsync(transactionId));

        await _transactions.DidNotReceive().DeleteAsync(Arg.Any<Guid>());
    }
}
