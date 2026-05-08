using Api.Shared.Domain.Entities;

namespace Api.Src.Domain.Entities;

/// <summary>
/// BudgetTemplate - template ngân sách mặc định
/// Admin tạo các template này để user có thể apply vào budget của họ
/// </summary>
public class BudgetTemplate : DeletionAuditedEntity
{
    public string Name { get; set; } = string.Empty;
    
    // Period type: WEEKLY, MONTHLY, YEARLY
    public string PeriodType { get; set; } = "MONTHLY";
    
    // Số tiền ngân sách mặc định
    public decimal Amount { get; set; }
    
    // Alert thresholds (%)
    public int AlertAt { get; set; } = 80;
    public bool IsAlertEnabled { get; set; } = true;
    
    // Có đang active không
    public bool IsActive { get; set; } = true;
}