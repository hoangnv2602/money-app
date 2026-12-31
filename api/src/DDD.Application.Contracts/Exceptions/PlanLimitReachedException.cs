namespace DDD.Exceptions;

/// <summary>
/// Thao tác vượt hạn mức của gói đang dùng. Middleware đổi thành 403 với mã
/// <c>PLAN_LIMIT_REACHED</c>.
/// </summary>
public class PlanLimitReachedException : Exception
{
    public PlanLimitReachedException(string message) : base(message)
    {
    }
}
