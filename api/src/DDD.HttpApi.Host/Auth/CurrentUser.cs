using System.Security.Claims;
using DDD.Abstractions;
using DDD.AdminUsers;
using DDD.Common;
using DDD.Localization;
using DDD.Roles;

namespace DDD.HttpApi.Host.Auth;

/// <summary>
/// Reads the caller's identity from the validated JWT of the current request.
/// </summary>
public class CurrentUser : ICurrentUser
{
    public const string CustomerIdClaim = "CustomerId";
    public const string AdminRole = "Admin";
    public const string DeviceIdHeader = "X-Device-Id";
    public const string TimeZoneHeader = "X-Time-Zone";

    private readonly IHttpContextAccessor _httpContextAccessor;

    public CurrentUser(IHttpContextAccessor httpContextAccessor)
    {
        _httpContextAccessor = httpContextAccessor;
    }

    private ClaimsPrincipal? Principal => _httpContextAccessor.HttpContext?.User;

    public bool IsAuthenticated => Principal?.Identity?.IsAuthenticated ?? false;

    public Guid? UserId => ParseGuid(Principal?.FindFirstValue(ClaimTypes.NameIdentifier));

    public Guid? CustomerId => ParseGuid(Principal?.FindFirstValue(CustomerIdClaim));

    public string? Email => Principal?.FindFirstValue(ClaimTypes.Email);

    public string? Role => Principal?.FindFirstValue(ClaimTypes.Role);

    public bool IsAdmin => CustomerId == null && IsAuthenticated;

    public string? DeviceId
        => _httpContextAccessor.HttpContext?.Request.Headers[DeviceIdHeader].ToString() is { Length: > 0 } id
            ? id
            : null;

    public string? TimeZone
        => _httpContextAccessor.HttpContext?.Request.Headers[TimeZoneHeader].ToString() is { } id && DayZone.IsKnown(id)
            ? id
            : null;

    public string? Language
        => Lang.Parse(_httpContextAccessor.HttpContext?.Request.Headers.AcceptLanguage.ToString());

    private static Guid? ParseGuid(string? value)
        => Guid.TryParse(value, out var parsed) ? parsed : null;
}
