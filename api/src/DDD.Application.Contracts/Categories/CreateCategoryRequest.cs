using DDD.Transactions;

namespace DDD.Categories;

public class CreateCategoryRequest
{
    public string Name { get; set; } = string.Empty;
    public string Color { get; set; } = "#2563EB";
    public string Icon { get; set; } = "category";
    public Guid CategoryGroupId { get; set; }

    /// <summary>
    /// Tên nhóm, để client gom danh mục thành từng thẻ mà không phải gọi thêm một
    /// endpoint nữa chỉ để tra tên.
    /// </summary>
    public string? CategoryGroupName { get; set; }

    /// <summary>
    /// Danh mục cha nếu muốn tạo danh mục con. Danh mục cha phải cùng nhóm, cùng loại
    /// thu/chi, và bản thân nó chưa có cha — tối đa 2 cấp.
    /// </summary>
    public Guid? ParentCategoryId { get; set; }

    public int TransactionType { get; set; }
    public int? SortOrder { get; set; }
}
