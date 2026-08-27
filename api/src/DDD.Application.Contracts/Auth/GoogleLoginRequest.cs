using DDD.Devices;

namespace DDD.Auth;

public class GoogleLoginRequest
{
    /// <summary>ID token (JWT) do Google SDK phía client cấp sau khi người dùng chọn tài khoản.</summary>
    public string IdToken { get; set; } = string.Empty;

    /// <summary>Bắt buộc, giống hệt <see cref="LoginRequest.Device"/> — Google Sign-In vẫn là tài khoản khách hàng.</summary>
    public DeviceRegistrationDto? Device { get; set; }

    /// <summary>Xem <see cref="LoginRequest.RevokeDeviceId"/>.</summary>
    public Guid? RevokeDeviceId { get; set; }
}
