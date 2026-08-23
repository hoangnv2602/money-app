using System.ComponentModel.DataAnnotations;
using DDD.Common;
using DDD.Customers;
using DDD.Transactions;

namespace DDD.Categories;

/// <summary>
/// Danh mục thu/chi. <see cref="CustomerId"/> null là danh mục hệ thống do admin quản lý,
/// dùng chung cho mọi người; có giá trị là danh mục người dùng tự tạo, chỉ mình họ thấy.
/// </summary>
public class Category : ISyncable
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    /// <summary>Null = danh mục hệ thống dùng chung.</summary>
    public Guid? CustomerId { get; set; }
    public Customer? Customer { get; set; }

    [Required]
    [MaxLength(100)]
    public string Name { get; set; } = string.Empty;

    [MaxLength(7)]
    public string Color { get; set; } = "#2563EB";

    [MaxLength(50)]
    public string Icon { get; set; } = "category";

    public Guid CategoryGroupId { get; set; }
    public CategoryGroup? CategoryGroup { get; set; }

    /// <summary>
    /// Danh mục cha nếu đây là danh mục con — null nghĩa là cấp cao nhất. Tối đa 2 cấp:
    /// một danh mục đã có cha thì không được làm cha của danh mục khác nữa, kiểm ở
    /// service chứ DB không tự chặn được kiểu ràng buộc này.
    /// </summary>
    public Guid? ParentCategoryId { get; set; }
    public Category? ParentCategory { get; set; }
    public ICollection<Category> ChildCategories { get; set; } = new List<Category>();

    public TransactionType TransactionType { get; set; }

    public bool IsActive { get; set; } = true;
    public int? SortOrder { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }

    /// <summary>Có giá trị nghĩa là bản ghi đã bị xoá; xem <see cref="ISoftDelete"/>.</summary>
    public DateTime? DeletedAt { get; set; }

    /// <summary>Danh mục hệ thống thì chỉ admin được sửa.</summary>
    public bool IsSystem => CustomerId == null;

    // Navigation
    public ICollection<Transaction> Transactions { get; set; } = new List<Transaction>();
}
