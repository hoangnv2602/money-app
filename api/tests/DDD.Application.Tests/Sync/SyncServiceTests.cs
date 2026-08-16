using DDD.Application.Common;
using DDD.Application.Contracts.Abstractions;
using DDD.Application.Sync;
using DDD.Domain.Interfaces.Repositories;
using NSubstitute;
using TransactionEntity = DDD.Domain.Entities.Transaction;
using WalletEntity = DDD.Domain.Entities.Wallet;

namespace DDD.Application.Tests.Sync;

public class SyncServiceTests
{
    private static readonly Guid CustomerId = Guid.Parse("11111111-1111-1111-1111-111111111111");
    private static readonly DateTime Base = new(2026, 8, 16, 0, 0, 0, DateTimeKind.Utc);

    private readonly ICurrentUser _currentUser = Substitute.For<ICurrentUser>();
    private readonly IWalletRepository _wallets = Substitute.For<IWalletRepository>();
    private readonly ISyncRepository _sync = Substitute.For<ISyncRepository>();

    public SyncServiceTests()
    {
        _currentUser.IsAuthenticated.Returns(true);
        _currentUser.IsAdmin.Returns(false);
        _currentUser.CustomerId.Returns(CustomerId);

        _sync.GetChangedWalletsAsync(default, default, default)
            .ReturnsForAnyArgs(Array.Empty<WalletEntity>());
        _sync.GetChangedTransactionsAsync(default, default, default)
            .ReturnsForAnyArgs(Array.Empty<TransactionEntity>());
        _sync.GetChangedCategoriesAsync(default, default, default)
            .ReturnsForAnyArgs(Array.Empty<Domain.Entities.Category>());
        _sync.GetChangedBudgetsAsync(default, default, default)
            .ReturnsForAnyArgs(Array.Empty<Domain.Entities.Budget>());
    }

    private SyncService CreateService() =>
        new(_sync, new ResourceGuard(_currentUser, _wallets));

    private static TransactionEntity Txn(int index) => new()
    {
        Id = Guid.NewGuid(),
        WalletId = Guid.NewGuid(),
        Description = $"Giao dịch {index}",
        Amount = 1000,
        CreatedAt = Base,
        UpdatedAt = Base.AddSeconds(index),
    };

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

        // Con trỏ là mốc của bản ghi đã gửi, không phải giờ hiện tại.
        Assert.Equal(page.Min(t => t.UpdatedAt), changes.ServerTime);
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
}
