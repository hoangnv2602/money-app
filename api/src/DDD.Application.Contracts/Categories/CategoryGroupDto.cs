namespace DDD.Categories;

public class CategoryGroupDto
{
    public Guid Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string Color { get; set; } = string.Empty;
    public string Icon { get; set; } = string.Empty;
    public Guid? ParentId { get; set; }
    public int? SortOrder { get; set; }
    public DateTime CreatedAt { get; set; }
    public List<CategoryGroupDto> Children { get; set; } = new();
    public List<CategoryDto> Categories { get; set; } = new();
}
