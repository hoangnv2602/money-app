using DDD.Abstractions;
using DDD.Categories;
using DDD.Common;
using DDD.Transactions;
using DDD.Wallets;
using NSubstitute;

namespace DDD.Application.Tests.Transactions;

/// <summary>
/// Description và Note có giới hạn ở DB (varchar 255 và 500). Để Postgres tự chặn thì
/// lỗi trả về là 22001 và người dùng chỉ nhận "A database error occurred" — không biết
/// trường nào quá dài, mà đó lại là lỗi họ tự sửa được.
/// </summary>
public class TransactionTextLimitTests
{
    private readonly ITransactionRepository _transactions = Substitute.For<ITransactionRepository>();
    private readonly IWalletRepository _wallets = Substitute.For<IWalletRepository>();
    private readonly ICategoryRepository _categories = Substitute.For<ICategoryRepository>();
    private readonly ICurrentUser _currentUser = Substitute.For<ICurrentUser>();

    private readonly Guid _customerId = Guid.NewGuid();
    private readonly Guid _fromWalletId = Guid.NewGuid();
    private readonly Guid _toWalletId = Guid.NewGuid();

    public TransactionTextLimitTests()
    {
        _currentUser.CustomerId.Returns(_customerId);

        foreach (var (id, name) in new[] { (_fromWalletId, "Tiền mặt"), (_toWalletId, "Momo") })
        {
            _wallets.GetByIdAsync(id).Returns(new Wallet
            {
                Id = id,
                CustomerId = _customerId,
                Name = name,
                Currency = "VND"
            });
        }
    }

    private TransactionService CreateService() => new(
        _transactions,
        _wallets,
        _categories,
        Substitute.For<DDD.WalletShares.IWalletShareRepository>(),
        Substitute.For<DDD.Customers.ICustomerRepository>(),
        Substitute.For<DDD.Events.IEventRepository>(),
        Substitute.For<DDD.RecurringRules.IRecurringRuleRepository>(),
        new DDD.Notifications.WalletActivityQueue(), new ResourceGuard(_currentUser, _wallets, Substitute.For<DDD.WalletShares.IWalletShareRepository>()));

    private CreateTransferRequest Transfer(string? description = null, string? note = null) => new()
    {
        FromWalletId = _fromWalletId,
        ToWalletId = _toWalletId,
        Amount = 100_000m,
        TransactionDate = DateTime.UtcNow,
        Description = description,
        Note = note
    };

    [Fact]
    public async Task Chuyen_tien_voi_ten_qua_dai_bi_tu_choi_som()
    {
        var request = Transfer(description: new string('x', 256));

        var ex = await Assert.ThrowsAsync<ArgumentException>(
            () => CreateService().CreateTransferAsync(request));

        Assert.Contains("255", ex.Message);
        await _transactions.DidNotReceive()
            .AddTransferAsync(Arg.Any<Transaction>(), Arg.Any<Transaction>());
    }

    [Fact]
    public async Task Chuyen_tien_voi_ghi_chu_qua_dai_bi_tu_choi_som()
    {
        var request = Transfer(note: new string('x', 501));

        var ex = await Assert.ThrowsAsync<ArgumentException>(
            () => CreateService().CreateTransferAsync(request));

        Assert.Contains("500", ex.Message);
        await _transactions.DidNotReceive()
            .AddTransferAsync(Arg.Any<Transaction>(), Arg.Any<Transaction>());
    }

    [Fact]
    public async Task Ghi_chu_dung_gioi_han_thi_van_chuyen_duoc()
    {
        var request = Transfer(note: new string('x', 500));

        await CreateService().CreateTransferAsync(request);

        await _transactions.Received(1)
            .AddTransferAsync(Arg.Any<Transaction>(), Arg.Any<Transaction>());
    }

    /// <summary>
    /// Mỗi vế mang nhãn theo chiều tiền, không nhét tên hai ví vào tên giao dịch: ví bên
    /// kia đã có ở CounterWalletId và client hiện nó ở dòng phụ.
    /// </summary>
    [Fact]
    public async Task Hai_ve_mang_nhan_theo_chieu_tien()
    {
        Transaction? outgoing = null;
        Transaction? incoming = null;
        await _transactions.AddTransferAsync(
            Arg.Do<Transaction>(t => outgoing = t),
            Arg.Do<Transaction>(t => incoming = t));

        await CreateService().CreateTransferAsync(Transfer());

        Assert.Equal("Chuyển tiền", outgoing!.Description);
        Assert.Equal("Nhận tiền", incoming!.Description);

        // Ví bên kia vẫn phải ghi lại, đó mới là chỗ client đọc ra "Đến Momo".
        Assert.Equal(_toWalletId, outgoing.CounterWalletId);
        Assert.Equal(_fromWalletId, incoming.CounterWalletId);
    }

    [Fact]
    public async Task Ten_tu_dat_thi_giu_nguyen_cho_ca_hai_ve()
    {
        Transaction? outgoing = null;
        Transaction? incoming = null;
        await _transactions.AddTransferAsync(
            Arg.Do<Transaction>(t => outgoing = t),
            Arg.Do<Transaction>(t => incoming = t));

        await CreateService().CreateTransferAsync(Transfer(description: "Góp tiền cưới"));

        Assert.Equal("Góp tiền cưới", outgoing!.Description);
        Assert.Equal("Góp tiền cưới", incoming!.Description);
    }
}
