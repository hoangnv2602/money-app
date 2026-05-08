namespace Api.Src.Application.Category.DTOs;

public class CategoryDto
{
    public int Id { get; set; }
    public int CategoryGroupId { get; set; }
    public string CategoryGroupName { get; set; } = string.Empty;
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public string? IconName { get; set; }
    public string? Color { get; set; }
    public int DisplayOrder { get; set; }
    public bool IsDefault { get; set; }
    public bool? IsDebit { get; set; }
    public DateTime CreationTime { get; set; }
}
