using Api.Shared.Domain.Entities;

namespace Api.Src.Domain.Entities;

/// <summary>
/// Category Group - nhóm thu/chi (vd: Thu nhập, Chi tiêu, Vay nợ)
/// </summary>
public class CategoryGroup : DeletionAuditedEntity
{
    public string Name { get; set; } = string.Empty;
    public string Code { get; set; } = string.Empty; // income, expense, debt
    public string Type { get; set; } = string.Empty; // INCOME, EXPENSE, DEBT
    public string? Description { get; set; }
    public string? IconName { get; set; } // Lucide icon name
    public string? Color { get; set; } // Hex color
    public int DisplayOrder { get; set; }
    public bool IsSystem { get; set; } // System default groups cannot be deleted
    
    // For debt type: IsDebit = true means you owe money, false means you are owed
    public bool? IsDebit { get; set; }
    
    // Navigation
    public ICollection<Category> Categories { get; set; } = new List<Category>();
}