namespace DDD.Abstractions.Infrastructure;

/// <param name="ReviewUrl">Trang đối chiếu chuyển khoản trên web admin.</param>
public record TransferReportedEmail(
    string CustomerName, string CustomerEmail, string PlanName, decimal Amount, string Code, string ReviewUrl);
