namespace DDD.Application.Contracts.Notification;

/// <summary>
/// Payload sent when a new user registers (mobile app)
/// </summary>
public record NewUserRegisteredEvent(
    Guid UserId,
    string FullName,
    string Email,
    DateTime CreatedAt
);

/// <summary>
/// Interface for pushing real-time notifications to connected admin clients.
/// Implementation lives in DDD.HttpApi.Host (SignalR is a hosting concern).
/// </summary>
public interface INotificationService
{
    /// <summary>
    /// Broadcast new user registration event to all connected admin web clients.
    /// </summary>
    Task NotifyNewUserRegisteredAsync(NewUserRegisteredEvent @event);
}