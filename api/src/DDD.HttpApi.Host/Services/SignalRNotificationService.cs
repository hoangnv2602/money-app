using DDD.Auth;
using DDD.HttpApi.Host.Extensions;
using DDD.HttpApi.Host.Hubs;
using DDD.Notifications;
using Microsoft.AspNetCore.SignalR;
using Microsoft.Extensions.Logging;

namespace DDD.HttpApi.Host.Services;

/// <summary>
/// SignalR-based notification broadcaster.
/// Registered in DI as INotificationService so AuthService can depend on the interface
/// without knowing about SignalR.
/// For multi-server deployments, configure Redis backplane in PresentationExtensions.cs
/// and this service will automatically scale across all server instances.
/// </summary>
public class SignalRNotificationService : INotificationService
{
    private readonly IHubContext<NotificationHub, INotificationClient> _hubContext;
    private readonly ILogger<SignalRNotificationService> _logger;

    public SignalRNotificationService(
        IHubContext<NotificationHub, INotificationClient> hubContext,
        ILogger<SignalRNotificationService> logger)
    {
        _hubContext = hubContext;
        _logger = logger;
    }

    public async Task NotifyNewUserRegisteredAsync(NewUserRegisteredEvent @event)
    {
        try
        {
            _logger.LogInformation(
                "Broadcasting NewUserRegistered event → user {UserId} ({FullName})",
                @event.UserId,
                @event.FullName);

            await _hubContext.Clients.All.OnNewUserRegistered(@event);

            _logger.LogInformation("Broadcast completed for user {UserId}", @event.UserId);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to broadcast NewUserRegistered for user {UserId}", @event.UserId);
            throw;
        }
    }

    public async Task NotifyTransferReportedAsync()
    {
        try
        {
            await _hubContext.Clients.All.OnTransferReported();
        }
        catch (Exception ex)
        {
            // Đơn đã lưu rồi: báo hỏng thì trang quản trị vẫn thấy ở lượt hỏi lại sau.
            _logger.LogError(ex, "Failed to broadcast TransferReported");
        }
    }
}
