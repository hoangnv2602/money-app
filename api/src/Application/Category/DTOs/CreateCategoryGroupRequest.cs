using System.ComponentModel.DataAnnotations;

namespace Api.Src.Application.Category.DTOs;

public class CreateCategoryGroupRequest
{
    [Required]
    [MaxLength(100)]
    public string Name { get; set; } = string.Empty;

    [Required]
    [MaxLength(50)]
    public string Code { get; set; } = string.Empty;

    [Required]
    [MaxLength(20)]
    public string Type { get; set; } = string.Empty;

    [MaxLength(500)]
    public string? Description { get; set; }

    [MaxLength(50)]
    public string? IconName { get; set; }

    [MaxLength(7)]
    public string? Color { get; set; }

    public int DisplayOrder { get; set; }
    public bool? IsDebit { get; set; }
}
