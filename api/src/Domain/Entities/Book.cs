using Api.Shared.Domain.Entities;

namespace Api.Src.Domain.Entities;

/// <summary>
/// Book - sổ chi tiêu của user
/// Mỗi user có thể có nhiều sổ (cá nhân, gia đình, công việc, etc.)
/// </summary>
public class Book : DeletionAuditedEntity
{
    public int CustomerId { get; set; }
    
    public string Name { get; set; } = string.Empty;
    
    public string? Description { get; set; }
    
    public string Icon { get; set; } = "📚"; // emoji icon
    
    public string Color { get; set; } = "#3B82F6"; // hex color
    
    // Loại book: PERSONAL, FAMILY, BUSINESS
    public string BookType { get; set; } = "PERSONAL";
    
    // Có phải book mặc định không (mỗi customer chỉ có 1 book default)
    public bool IsDefault { get; set; } = false;
    
    // Có đang active không
    public bool IsActive { get; set; } = true;
    
    // Tổng chi tiêu trong book
    public decimal TotalSpent { get; set; } = 0;
    
    // Tổng thu nhập trong book
    public decimal TotalIncome { get; set; } = 0;
    
    // Navigation
    public Customer Customer { get; set; } = null!;
}