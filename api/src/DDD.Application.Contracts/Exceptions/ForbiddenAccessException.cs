namespace DDD.Application.Contracts.Exceptions;

/// <summary>
/// Thrown when an authenticated caller tries to reach a resource that belongs to someone else.
/// Mapped to HTTP 403 by the global exception middleware.
/// </summary>
public class ForbiddenAccessException : Exception
{
    public ForbiddenAccessException()
        : base("You do not have access to this resource.")
    {
    }

    public ForbiddenAccessException(string message) : base(message)
    {
    }
}
