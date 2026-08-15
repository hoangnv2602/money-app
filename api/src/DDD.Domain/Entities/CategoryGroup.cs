using System.ComponentModel.DataAnnotations;

namespace DDD.Domain.Entities;

public class CategoryGroup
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

    public Guid? ParentId { get; set; }
    public CategoryGroup? Parent { get; set; }

    public int? SortOrder { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }

    // Navigation
    public ICollection<CategoryGroup> Children { get; set; } = new List<CategoryGroup>();
    public ICollection<Category> Categories { get; set; } = new List<Category>();
}