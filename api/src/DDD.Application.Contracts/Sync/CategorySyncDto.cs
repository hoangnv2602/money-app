using DDD.Transactions;

namespace DDD.Sync;

public class CategorySyncDto
{
    public string Name { get; set; } = string.Empty;
    public string? CategoryGroupName { get; set; }

    /// <summary>Null = danh mục cấp cao nhất. Tối đa 2 cấp.</summary>
    public Guid? ParentCategoryId { get; set; }
    public string? ParentCategoryName { get; set; }

    public string Icon { get; set; } = "category";
    public string Color { get; set; } = "#2563EB";
    public int TransactionType { get; set; }
    public bool IsActive { get; set; }

    /// <summary>Danh mục hệ thống thì app không cho sửa/xoá.</summary>
    public bool IsSystem { get; set; }
    public DateTime CreatedAt { get; set; }

    /// <summary>
    /// Chủ của danh mục khi đó là người đang chia sẻ ví cho mình. Máy cần tên và icon để
    /// hiện giao dịch, nhưng không được trộn vào danh mục của mình.
    /// </summary>
    public Guid? OwnerId { get; set; }
}
