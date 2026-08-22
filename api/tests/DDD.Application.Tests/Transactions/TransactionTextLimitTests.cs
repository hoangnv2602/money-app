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
        new ResourceGuard(_currentUser, _wallets));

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
    /// Tên mặc định là "Chuyển tiền: {ví nguồn} → {ví đích}". Tên ví tối đa 100 ký tự
    /// mỗi bên, nên chuỗi ghép lại vẫn phải nằm trong 255.
    /// </summary>
    [Fact]
    public async Task Ten_mac_dinh_ghep_tu_hai_ten_vi_dai_nhat_van_vua_cot()
    {
        var longName = new string('v', 100);
        foreach (var id in new[] { _fromWalletId, _toWalletId })
        {
            _wallets.GetByIdAsync(id).Returns(new Wallet
            {
                Id = id,
                CustomerId = _customerId,
                Name = longName,
                Currency = "VND"
            });
        }

        Transaction? saved = null;
        await _transactions.AddTransferAsync(
            Arg.Do<Transaction>(t => saved = t), Arg.Any<Transaction>());

        await CreateService().CreateTransferAsync(Transfer());

        Assert.NotNull(saved);
        Assert.True(saved!.Description.Length <= 255,
            $"tên mặc định dài {saved.Description.Length} ký tự, vượt cột 255");
    }
}
