using DDD.Transactions;

namespace DDD.Categories;

public class CategoryDto
{
    public Guid Id { get; set; }

    /// <summary>Null với danh mục hệ thống dùng chung.</summary>
    public Guid? CustomerId { get; set; }

    /// <summary>Danh mục hệ thống thì người dùng không sửa/xoá được.</summary>
    public bool IsSystem { get; set; }

    public string Name { get; set; } = string.Empty;
    public string Color { get; set; } = string.Empty;
    public string Icon { get; set; } = string.Empty;
    public Guid CategoryGroupId { get; set; }

    /// <summary>
    /// Tên nhóm, để client gom danh mục thành từng thẻ mà không phải gọi thêm một
    /// endpoint nữa chỉ để tra tên.
    /// </summary>
    public string? CategoryGroupName { get; set; }

    /// <summary>Null = danh mục cấp cao nhất. Tối đa 2 cấp.</summary>
    public Guid? ParentCategoryId { get; set; }

    /// <summary>Tên danh mục cha, kèm sẵn để client khỏi tra thêm.</summary>
    public string? ParentCategoryName { get; set; }

    public int TransactionType { get; set; }
    public bool IsActive { get; set; }
    public int? SortOrder { get; set; }
}
