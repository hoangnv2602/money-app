using System.ComponentModel.DataAnnotations;

namespace Api.Src.Application.Subscription.DTOs;

public class UpdateSubscriptionRequest
{
    [MaxLength(20)]
    public string? PlanType { get; set; }

    public string? Status { get; set; }
    public DateTime? EndDate { get; set; }
    public string? PaymentMethod { get; set; }
    public string? PaymentProvider { get; set; }
    public string? PaymentTransactionId { get; set; }
    public bool? AutoRenew { get; set; }
}
