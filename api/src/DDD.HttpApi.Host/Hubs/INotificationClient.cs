using DDD.Application.Contracts.Notification;

namespace DDD.HttpApi.Host.Hubs;

/// <summary>
/// Client-side callbacks exposed by the NotificationHub server.
/// All methods are invoked by the server to push data to connected clients.
/// </summary>
public interface INotificationClient
{
    /// <summary>
    /// Fired when a new user registers from mobile app or client app
    /// </summary>
    Task OnNewUserRegistered(NewUserRegisteredEvent @event);

    /// <summary>
    /// General broadcast message received from an admin
    /// </summary>
    Task ReceiveBroadcast(string message);
}