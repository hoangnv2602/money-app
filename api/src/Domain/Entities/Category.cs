using Api.Shared.Domain.Entities;

namespace Api.Src.Domain.Entities;

/// <summary>
/// Category - danh mục con thuộc category group (vd: Lương, Ăn uống, Mua sắm)
/// </summary>
public class Category : DeletionAuditedEntity
{
    public int CategoryGroupId { get; set; }
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public string? IconName { get; set; }
    public string? Color { get; set; }
    public int DisplayOrder { get; set; }
    public bool IsDefault { get; set; } // Default category cho customer mới
    
    // For DEBT type categories: null = N/A, true = Vay (you owe), false = Nợ (they owe you)
    public bool? IsDebit { get; set; }
    
    // Navigation
    public CategoryGroup CategoryGroup { get; set; } = null!;
    public ICollection<Transaction> Transactions { get; set; } = new List<Transaction>();
}