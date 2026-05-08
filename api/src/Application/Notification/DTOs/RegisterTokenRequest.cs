namespace Api.Src.Application.Notification.DTOs;

public class RegisterTokenRequest
{
    public string Token { get; set; } = string.Empty;
    public string? DeviceId { get; set; }
    public string? DeviceName { get; set; }
    public string? DeviceType { get; set; }
}
