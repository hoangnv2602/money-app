using System.ComponentModel.DataAnnotations;

namespace Api.Src.Application.Subscription.DTOs;

public class CreateSubscriptionRequest
{
    [Required]
    public int CustomerId { get; set; }

    [Required]
    [MaxLength(20)]
    public string PlanType { get; set; } = "MONTHLY";

    [Required]
    [Range(0.01, double.MaxValue)]
    public decimal Amount { get; set; }

    public string? PaymentMethod { get; set; }
    public string? PaymentProvider { get; set; }
    public string? PaymentTransactionId { get; set; }

    public bool AutoRenew { get; set; } = true;
}
