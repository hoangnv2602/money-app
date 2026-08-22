namespace DDD.Categories;

public class CreateCategoryGroupRequest
{
    public string Name { get; set; } = string.Empty;
    public string Color { get; set; } = "#2563EB";
    public string Icon { get; set; } = "category";
    public Guid? ParentId { get; set; }
    public int? SortOrder { get; set; }
}
