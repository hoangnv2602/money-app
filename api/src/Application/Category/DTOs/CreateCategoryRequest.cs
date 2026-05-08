using System.ComponentModel.DataAnnotations;

namespace Api.Src.Application.Category.DTOs;

public class CreateCategoryRequest
{
    [Required]
    public int CategoryGroupId { get; set; }

    [Required]
    [MaxLength(100)]
    public string Name { get; set; } = string.Empty;

    [MaxLength(500)]
    public string? Description { get; set; }

    [MaxLength(50)]
    public string? IconName { get; set; }

    [MaxLength(7)]
    public string? Color { get; set; }

    public int DisplayOrder { get; set; }
    public bool IsDefault { get; set; }
    public bool? IsDebit { get; set; }
}
