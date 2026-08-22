using System.Security.Claims;
using DDD.Abstractions;
using DDD.AdminUsers;
using DDD.Roles;

namespace DDD.HttpApi.Host.Auth;

/// <summary>
/// Reads the caller's identity from the validated JWT of the current request.
/// </summary>
public class CurrentUser : ICurrentUser
{
    public const string CustomerIdClaim = "CustomerId";
    public const string AdminRole = "Admin";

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

    private static Guid? ParseGuid(string? value)
        => Guid.TryParse(value, out var parsed) ? parsed : null;
}
