using DDD.AdminUsers;
using DDD.Roles;

namespace DDD.Abstractions;

/// <summary>
/// Identity of the caller behind the current request, resolved from the JWT claims.
/// Application services depend on this instead of trusting ids supplied by the client.
/// </summary>
public interface ICurrentUser
{
    bool IsAuthenticated { get; }

    /// <summary>Admin id or customer id, depending on who is logged in.</summary>
    Guid? UserId { get; }

    /// <summary>Set only for customer (mobile app) tokens.</summary>
    Guid? CustomerId { get; }

    string? Email { get; }

    string? Role { get; }

    bool IsAdmin { get; }

    /// <summary>
    /// Id máy đang gọi, do app tự khai trong header. Chỉ dùng để khỏi báo lại cho chính máy
    /// vừa ghi; không được dùng để cấp quyền vì ai cũng khai được.
    /// </summary>
    string? DeviceId { get; }

    /// <summary>Múi giờ máy đang gọi, tên IANA; null khi client không gửi hoặc gửi tên lạ.</summary>
    string? TimeZone { get; }

    /// <summary>"vi" hoặc "en" theo Accept-Language; null khi client không gửi.</summary>
    string? Language { get; }
}
