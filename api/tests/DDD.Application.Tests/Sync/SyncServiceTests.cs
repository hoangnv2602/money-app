using DDD.Abstractions;
using DDD.Budgets;
using DDD.Categories;
using DDD.Common;
using DDD.Sync;
using DDD.Transactions;
using DDD.Customers;
using DDD.Wallets;
using DDD.WalletShares;
using NSubstitute;

namespace DDD.Application.Tests.Sync;

public class SyncServiceTests
{
    private static readonly Guid CustomerId = Guid.Parse("11111111-1111-1111-1111-111111111111");
    private static readonly DateTime Base = new(2026, 8, 16, 0, 0, 0, DateTimeKind.Utc);

    private readonly ICurrentUser _currentUser = Substitute.For<ICurrentUser>();
    private readonly IWalletRepository _wallets = Substitute.For<IWalletRepository>();
    private readonly IWalletShareRepository _shares = Substitute.For<IWalletShareRepository>();
    private readonly ICustomerRepository _customers = Substitute.For<ICustomerRepository>();
    private readonly ISyncRepository _sync = Substitute.For<ISyncRepository>();

    public SyncServiceTests()
    {
        _currentUser.IsAuthenticated.Returns(true);
        _currentUser.IsAdmin.Returns(false);
        _currentUser.CustomerId.Returns(CustomerId);

        _shares.GetAcceptedByCustomerAsync(default).ReturnsForAnyArgs(Array.Empty<WalletShare>());
        _sync.GetChangedWalletsAsync(default, default, default)
            .ReturnsForAnyArgs(Array.Empty<Wallet>());
        _sync.GetChangedTransactionsAsync(default, default, default)
            .ReturnsForAnyArgs(Array.Empty<Transaction>());
        _sync.GetChangedCategoriesAsync(default, default, default)
            .ReturnsForAnyArgs(Array.Empty<Category>());
        _sync.GetChangedBudgetsAsync(default, default, default)
            .ReturnsForAnyArgs(Array.Empty<Budget>());
    }

    private SyncService CreateService() =>
        new(_sync, _shares, _customers, new ResourceGuard(_currentUser, _wallets, _shares));

    private static Transaction Txn(int index) => new()
    {
        Id = Guid.NewGuid(),
        WalletId = Guid.NewGuid(),
        Description = $"Giao dịch {index}",
        Amount = 1000,
        CreatedAt = Base,
        UpdatedAt = Base.AddSeconds(index),
    };

    [Fact]
    public async Task Ghi_lại_múi_giờ_của_máy_và_app_cũ_không_gửi_thì_giữ_nguyên()
    {
        await CreateService().GetChangesAsync(null);
        await _customers.DidNotReceiveWithAnyArgs().SetTimeZoneAsync(default, default!);

        _currentUser.TimeZone.Returns("America/New_York");
        await CreateService().GetChangesAsync(null);
        await _customers.Received(1).SetTimeZoneAsync(CustomerId, "America/New_York");
    }

    [Fact]
    public async Task Bản_ghi_đã_xoá_gửi_xuống_dưới_dạng_bia_mộ()
    {
        var deleted = Txn(1);
        deleted.DeletedAt = Base.AddMinutes(5);

        _sync.GetChangedTransactionsAsync(default, default, default)
            .ReturnsForAnyArgs(new[] { deleted });

        var changes = await CreateService().GetChangesAsync(null);

        var item = Assert.Single(changes.Transactions);
        Assert.True(item.IsDeleted);
        Assert.Null(item.Data);
        Assert.Equal(deleted.Id, item.Id);
    }

    [Fact]
    public async Task Bản_ghi_còn_sống_gửi_kèm_dữ_liệu()
    {
        _sync.GetChangedTransactionsAsync(default, default, default)
            .ReturnsForAnyArgs(new[] { Txn(1) });

        var changes = await CreateService().GetChangesAsync(null);

        var item = Assert.Single(changes.Transactions);
        Assert.False(item.IsDeleted);
        Assert.NotNull(item.Data);
    }

    [Fact]
    public async Task Không_có_gì_đổi_thì_con_trỏ_nhảy_tới_hiện_tại()
    {
        var before = DateTime.UtcNow;

        var changes = await CreateService().GetChangesAsync(Base);

        Assert.False(changes.HasMore);
        Assert.InRange(changes.ServerTime, before, DateTime.UtcNow);
    }

    /// <summary>
    /// Đây là chỗ dễ mất dữ liệu nhất: cắt bớt mà vẫn đẩy con trỏ tới hiện tại thì phần
    /// chưa gửi nằm lại phía sau mốc đó và client không bao giờ hỏi tới nữa.
    /// </summary>
    [Fact]
    public async Task Cắt_bớt_thì_con_trỏ_lùi_về_bản_ghi_cuối_cùng_đã_gửi()
    {
        var page = Enumerable.Range(1, 500).Select(Txn).ToArray();

        _sync.GetChangedTransactionsAsync(default, default, default)
            .ReturnsForAnyArgs(page);

        var changes = await CreateService().GetChangesAsync(null);

        Assert.True(changes.HasMore);

        Assert.Equal(page[^1].UpdatedAt, changes.ServerTime);
    }

    [Fact]
    public async Task Mốc_giờ_địa_phương_được_quy_về_UTC_trước_khi_hỏi_kho()
    {
        var local = new DateTime(2026, 8, 16, 7, 0, 0, DateTimeKind.Local);

        await CreateService().GetChangesAsync(local);

        await _sync.Received(1).GetChangedTransactionsAsync(
            CustomerId,
            Arg.Is<DateTime?>(d => d.HasValue && d.Value.Kind == DateTimeKind.Utc),
            Arg.Any<int>());
    }

    /// <summary>Nhập một file là cả nghìn giao dịch cùng mốc, kho trả trọn nhóm nên trang dài hơn trần.</summary>
    [Fact]
    public async Task Trang_dài_hơn_trần_vẫn_báo_còn_nữa()
    {
        var page = Enumerable.Range(1, 800).Select(_ => Txn(1)).ToArray();
        _sync.GetChangedTransactionsAsync(default, default, default).ReturnsForAnyArgs(page);

        var changes = await CreateService().GetChangesAsync(null);

        Assert.True(changes.HasMore);
        Assert.Equal(800, changes.Transactions.Count);
        Assert.Equal(page[0].UpdatedAt, changes.ServerTime);
    }

    /// <summary>Ví ít thay đổi không được kéo con trỏ của trang giao dịch về lại từ đầu.</summary>
    [Fact]
    public async Task Loại_đã_gửi_hết_không_giữ_con_trỏ_lại()
    {
        var page = Enumerable.Range(1, 500).Select(Txn).ToArray();
        _sync.GetChangedTransactionsAsync(default, default, default).ReturnsForAnyArgs(page);
        _sync.GetChangedWalletsAsync(default, default, default)
            .ReturnsForAnyArgs(new[] { new Wallet { CustomerId = CustomerId, UpdatedAt = Base } });

        var changes = await CreateService().GetChangesAsync(null);

        Assert.Equal(page[^1].UpdatedAt, changes.ServerTime);
    }

    [Fact]
    public async Task Ví_được_chia_sẻ_không_mang_cờ_mặc_định_và_không_tính_vào_tổng()
    {
        var ownerId = Guid.NewGuid();
        var wallet = new Wallet { CustomerId = ownerId, IsDefault = true, Icon = "safe", UpdatedAt = Base };
        _sync.GetChangedWalletsAsync(default, default, default).ReturnsForAnyArgs(new[] { wallet });
        _shares.GetAcceptedByCustomerAsync(CustomerId).Returns(new[]
        {
            new WalletShare
            {
                WalletId = wallet.Id, Wallet = wallet, CustomerId = CustomerId,
                Permission = WalletSharePermission.Write, AcceptedAt = Base
            }
        });

        var changes = await CreateService().GetChangesAsync(null);

        var data = Assert.IsType<WalletSyncDto>(Assert.Single(changes.Wallets).Data);
        Assert.Equal("safe", data.Icon);
        Assert.False(data.IsDefault);
        Assert.True(data.ExcludeFromTotal);
        var shared = Assert.Single(changes.SharedWallets);
        Assert.Equal((wallet.Id, ownerId, 2), (shared.WalletId, shared.OwnerId, shared.Permission));
    }

    [Fact]
    public async Task Giao_dịch_chuyển_sang_ví_riêng_của_chủ_ví_thì_người_xem_chung_nhận_bia_mộ()
    {
        var moved = Txn(1);
        moved.Wallet = new Wallet { Id = moved.WalletId, CustomerId = Guid.NewGuid() };
        moved.MovedFromWalletId = Guid.NewGuid();
        _sync.GetChangedTransactionsAsync(default, default, default).ReturnsForAnyArgs(new[] { moved });

        var item = Assert.Single((await CreateService().GetChangesAsync(null)).Transactions);

        Assert.True(item.IsDeleted);
        Assert.Null(item.Data);
    }

    [Fact]
    public async Task Chính_chủ_ví_vẫn_thấy_giao_dịch_vừa_chuyển_ví()
    {
        var moved = Txn(1);
        moved.Wallet = new Wallet { Id = moved.WalletId, CustomerId = CustomerId };
        moved.MovedFromWalletId = Guid.NewGuid();
        _sync.GetChangedTransactionsAsync(default, default, default).ReturnsForAnyArgs(new[] { moved });

        Assert.False(Assert.Single((await CreateService().GetChangesAsync(null)).Transactions).IsDeleted);
    }
}
