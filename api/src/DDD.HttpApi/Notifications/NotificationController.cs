using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace DDD.Notifications;

[ApiController]
[Route("api/notifications")]
[Authorize]
public class NotificationController : ControllerBase
{
    private readonly IAppNotificationService _notifications;

    public NotificationController(IAppNotificationService notifications)
    {
        _notifications = notifications;
    }

    [HttpGet]
    public async Task<ActionResult<List<AppNotificationDto>>> GetMine() => Ok(await _notifications.GetMineAsync());

    [HttpPut("read")]
    public async Task<IActionResult> MarkRead([FromBody] MarkNotificationsReadRequest request)
    {
        await _notifications.MarkReadAsync(request);
        return NoContent();
    }
}
