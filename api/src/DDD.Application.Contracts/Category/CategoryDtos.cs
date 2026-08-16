namespace DDD.Application.Contracts.Category;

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
    public int TransactionType { get; set; }
    public bool IsActive { get; set; }
    public int? SortOrder { get; set; }
}

public class CreateCategoryGroupRequest
{
    public string Name { get; set; } = string.Empty;
    public string Color { get; set; } = "#2563EB";
    public string Icon { get; set; } = "category";
    public Guid? ParentId { get; set; }
    public int? SortOrder { get; set; }
}

public class UpdateCategoryGroupRequest
{
    public string? Name { get; set; }
    public string? Color { get; set; }
    public string? Icon { get; set; }
    public int? SortOrder { get; set; }
}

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
    public int TransactionType { get; set; }
    public int? SortOrder { get; set; }
}

public class UpdateCategoryRequest
{
    public string? Name { get; set; }
    public string? Color { get; set; }
    public string? Icon { get; set; }
    public int? SortOrder { get; set; }
    public bool? IsActive { get; set; }
}