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
}
