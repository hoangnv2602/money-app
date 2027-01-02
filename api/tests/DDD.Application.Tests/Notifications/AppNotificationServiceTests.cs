using DDD.Abstractions;
using DDD.Common;
using DDD.Notifications;
using DDD.Wallets;
using DDD.WalletShares;
using NSubstitute;

namespace DDD.Application.Tests.Notifications;

public class AppNotificationServiceTests
{
    private static readonly Guid CustomerId = Guid.NewGuid();
    private readonly IAppNotificationRepository _notifications = Substitute.For<IAppNotificationRepository>();
    private readonly AppNotificationService _service;

    public AppNotificationServiceTests()
    {
        var user = Substitute.For<ICurrentUser>();
        user.CustomerId.Returns(CustomerId);
        _service = new AppNotificationService(_notifications, new ResourceGuard(
            user, Substitute.For<IWalletRepository>(), Substitute.For<IWalletShareRepository>()));
    }

    [Fact]
    public async Task Chỉ_đọc_thông_báo_của_chính_mình()
    {
        _notifications.GetLatestAsync(CustomerId, Arg.Any<int>()).Returns([
            new AppNotification { Type = "bill", RelatedId = "1", Title = "Mới" },
            new AppNotification { Type = "budget", Title = "Cũ", ReadAt = DateTime.UtcNow }
        ]);

        Assert.Equal([("Mới", false), ("Cũ", true)], (await _service.GetMineAsync()).Select(n => (n.Title, n.IsRead)));
    }

    [Fact]
    public async Task Đánh_dấu_đã_đọc_tới_đúng_mốc_và_mốc_phải_có_múi_giờ()
    {
        var upTo = new DateTime(2027, 1, 2, 3, 0, 0, DateTimeKind.Utc);

        await _service.MarkReadAsync(new MarkNotificationsReadRequest { UpTo = upTo });
        await _notifications.Received(1).MarkReadAsync(CustomerId, upTo);

        await Assert.ThrowsAsync<ArgumentException>(() => _service.MarkReadAsync(
            new MarkNotificationsReadRequest { UpTo = DateTime.SpecifyKind(upTo, DateTimeKind.Unspecified) }));
    }
}
