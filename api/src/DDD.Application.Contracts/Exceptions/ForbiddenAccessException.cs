using DDD.Localization;

namespace DDD.Exceptions;

/// <summary>
/// Thrown when an authenticated caller tries to reach a resource that belongs to someone else.
/// Mapped to HTTP 403 by the global exception middleware.
/// </summary>
public class ForbiddenAccessException : Exception
{
    public ForbiddenAccessException()
        : base(Lang.Pick("Bạn không có quyền xem mục này.", "You don't have permission to view this."))
    {
    }

    public ForbiddenAccessException(string message) : base(message)
    {
    }
}
