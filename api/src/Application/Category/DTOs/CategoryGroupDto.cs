namespace Api.Src.Application.Category.DTOs;

public class CategoryGroupDto
{
    public int Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string Code { get; set; } = string.Empty;
    public string Type { get; set; } = string.Empty;
    public string? Description { get; set; }
    public string? IconName { get; set; }
    public string? Color { get; set; }
    public int DisplayOrder { get; set; }
    public bool IsSystem { get; set; }
    public bool? IsDebit { get; set; }
    public int CategoryCount { get; set; }
    public DateTime CreationTime { get; set; }
    public IEnumerable<CategoryDto> Categories { get; set; } = Enumerable.Empty<CategoryDto>();
}
