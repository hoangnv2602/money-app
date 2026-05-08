using Api.Shared.Domain.Entities;

namespace Api.Src.Domain.Entities;

/// <summary>
/// Subscription - pro subscription của customer
/// </summary>
public class Subscription : DeletionAuditedEntity
{
    public int CustomerId { get; set; }
    
    // Loại: MONTHLY, YEARLY
    public string PlanType { get; set; } = "MONTHLY";
    
    // Trạng thái: ACTIVE, EXPIRED, CANCELLED, PENDING
    public string Status { get; set; } = "PENDING";
    
    // Ngày bắt đầu
    public DateTime StartDate { get; set; }
    
    // Ngày hết hạn
    public DateTime EndDate { get; set; }
    
    // Số tiền đã thanh toán
    public decimal Amount { get; set; }
    
    // Payment method: CARD, BANK_TRANSFER, E-WALLET
    public string? PaymentMethod { get; set; }
    
    // Payment provider: STRIPE, MOMO, VNPAY
    public string? PaymentProvider { get; set; }
    
    // Transaction ID từ payment provider
    public string? PaymentTransactionId { get; set; }
    
    // Có auto renew không
    public bool AutoRenew { get; set; } = true;
    
    // Navigation
    public Customer Customer { get; set; } = null!;
}