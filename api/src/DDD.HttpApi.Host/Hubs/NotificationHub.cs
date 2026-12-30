using System.Security.Claims;
using DDD.AdminUsers;
using DDD.Notifications;
using DDD.Roles;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.SignalR;
using Microsoft.Extensions.Logging;

namespace DDD.HttpApi.Host.Hubs;

/// <summary>
/// SignalR Hub for real-time notifications to admin web clients.
/// Yêu cầu JWT hợp lệ và có claim CustomerId == null (tức là admin, không phải customer).
/// Vai trò "All" hay "Custom" không liên quan — chỉ cần là admin.
/// </summary>
[Authorize(Policy = "RequireAdmin")]
public class NotificationHub : Hub<INotificationClient>
{
    private readonly ILogger<NotificationHub> _logger;

    public NotificationHub(ILogger<NotificationHub> logger)
    {
        _logger = logger;
    }

    public override async Task OnConnectedAsync()
    {
        var userId = Context.UserIdentifier ?? "unknown";
        var userRole = Context.User?.FindFirst(ClaimTypes.Role)?.Value ?? "unknown";

        _logger.LogInformation(
            "SignalR client connected: {ConnectionId}, User: {UserId}, Role: {Role}",
            Context.ConnectionId,
            userId,
            userRole);

        await base.OnConnectedAsync();
    }

    public override async Task OnDisconnectedAsync(Exception? exception)
    {
        if (exception != null)
        {
            _logger.LogWarning(exception,
                "SignalR client disconnected with error: {ConnectionId}",
                Context.ConnectionId);
        }
        else
        {
            _logger.LogInformation(
                "SignalR client disconnected: {ConnectionId}",
                Context.ConnectionId);
        }

        await base.OnDisconnectedAsync(exception);
    }

    /// <summary>
    /// Admin can send a broadcast message to all other connected admins
    /// </summary>
    public async Task SendBroadcastMessage(string message)
    {
        var senderId = Context.UserIdentifier ?? "unknown";
        _logger.LogInformation("Admin {UserId} sent broadcast: {Message}", senderId, message);

        await Clients.Others.ReceiveBroadcast($"Admin {senderId}: {message}");
    }
}
