namespace DDD.Abstractions.Infrastructure;

/// <param name="EndDate">Ngày hết hạn theo giờ Việt Nam.</param>
public record PlanActivatedEmail(string PlanName, decimal Amount, string Code, DateOnly EndDate);
