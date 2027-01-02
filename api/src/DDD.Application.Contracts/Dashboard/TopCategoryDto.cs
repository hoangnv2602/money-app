using DDD.Categories;

namespace DDD.Dashboard;

public class TopCategoryDto
{
    public Guid Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string Icon { get; set; } = string.Empty;

    /// <summary>Số giao dịch thuộc danh mục này. Category gắn với giao dịch, không gắn với sổ.</summary>
    public int TransactionCount { get; set; }
}
