using DDD.Common;
using DDD.Localization;

namespace DDD.Notifications;

public class AppNotificationService : IAppNotificationService
{
    private const int MaxItems = 100;

    private readonly IAppNotificationRepository _notifications;
    private readonly ResourceGuard _guard;

    public AppNotificationService(IAppNotificationRepository notifications, ResourceGuard guard)
    {
        _notifications = notifications;
        _guard = guard;
    }

    public async Task<List<AppNotificationDto>> GetMineAsync() =>
        (await _notifications.GetLatestAsync(_guard.RequireCustomerId(), MaxItems))
            .Select(n => new AppNotificationDto
            {
                Id = n.Id,
                Type = n.Type,
                RelatedId = n.RelatedId,
                Title = n.Title,
                Body = n.Body,
                CreatedAt = n.CreatedAt,
                IsRead = n.ReadAt != null,
            })
            .ToList();

    public Task MarkReadAsync(MarkNotificationsReadRequest request)
    {
        var customerId = _guard.RequireCustomerId();
        if (request.UpTo.Kind == DateTimeKind.Unspecified)
            throw new ArgumentException(Lang.Pick("Thời điểm phải kèm múi giờ.", "The time must include a time zone."));

        return _notifications.MarkReadAsync(customerId, request.UpTo.ToUniversalTime());
    }
}
