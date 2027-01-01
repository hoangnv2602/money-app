namespace DDD.Exceptions;

/// <summary>Dịch vụ bên ngoài không dùng được lúc này. Middleware đổi thành 503.</summary>
public class ServiceUnavailableException : Exception
{
    public ServiceUnavailableException(string message, Exception? inner = null) : base(message, inner)
    {
    }
}
