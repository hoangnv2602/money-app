using Api.Shared.Domain.Entities;

namespace Api.Src.Domain.Entities;

/// <summary>
/// Budget - ngân sách cho từng category của customer
/// Mỗi customer có thể có nhiều budgets cho các category khác nhau
/// </summary>
public class Budget : DeletionAuditedEntity
{
    public int CustomerId { get; set; }
    public int CategoryId { get; set; } // Category mà budget này áp dụng
    
    // Period type: WEEKLY, MONTHLY, YEARLY
    public string PeriodType { get; set; } = "MONTHLY";
    
    // Số tiền ngân sách
    public decimal Amount { get; set; }
    
    // Số tiền đã chi trong period hiện tại
    public decimal Spent { get; set; } = 0;
    
    //剩余金额 (Amount - Spent)
    public decimal Remaining => Amount - Spent;
    
    // Tỷ lệ sử dụng (0-100%)
    public double UsagePercentage => Amount > 0 ? (double)(Spent / Amount * 100) : 0;
    
    // Ngày bắt đầu và kết thúc period hiện tại
    public DateTime PeriodStart { get; set; }
    public DateTime PeriodEnd { get; set; }
    
    // Có đang active không
    public bool IsActive { get; set; } = true;
    
    // Alert thresholds (%)
    public int AlertAt { get; set; } = 80; // Alert khi đạt 80%
    public bool IsAlertEnabled { get; set; } = true;
    
    // Đã thông báo chưa (tránh spam notification)
    public bool IsAlertSent { get; set; } = false;
    public DateTime? LastAlertAt { get; set; }
    
    // Navigation
    public Customer Customer { get; set; } = null!;
    public Category Category { get; set; } = null!;
}