namespace DDD.Payments;

public class TransferOrderDto
{
    public Guid Id { get; set; }
    public Guid SubscriptionPlanId { get; set; }
    public string PlanName { get; set; } = string.Empty;
    public string Code { get; set; } = string.Empty;
    public decimal Amount { get; set; }

    /// <summary>Xem <see cref="TransferOrderStatus"/>.</summary>
    public int Status { get; set; }

    public DateTime CreatedAt { get; set; }
    public DateTime? ReportedAt { get; set; }
    public DateTime? ProcessedAt { get; set; }

    /// <summary>Chỉ có trong danh sách của quản trị.</summary>
    public string? CustomerName { get; set; }
    public string? CustomerEmail { get; set; }
}
