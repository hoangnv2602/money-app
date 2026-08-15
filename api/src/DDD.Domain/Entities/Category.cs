using System.ComponentModel.DataAnnotations;

namespace DDD.Domain.Entities;

public class Category
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    [Required]
    [MaxLength(100)]
    public string Name { get; set; } = string.Empty;

    [MaxLength(7)]
    public string Color { get; set; } = "#2563EB";

    [MaxLength(50)]
    public string Icon { get; set; } = "category";

    public Guid CategoryGroupId { get; set; }
    public CategoryGroup? CategoryGroup { get; set; }

    public int TransactionType { get; set; } // 1=Income, 2=Expense, 3=Debt

    public bool IsActive { get; set; } = true;
    public int? SortOrder { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }

    // Navigation
    public ICollection<BookTransaction> Transactions { get; set; } = new List<BookTransaction>();
}