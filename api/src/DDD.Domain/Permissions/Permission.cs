using System.ComponentModel.DataAnnotations;
using DDD.Roles;

namespace DDD.Permissions;

/// <summary>
/// Một quyền đơn lẻ, ví dụ "customers.create".
/// Dữ liệu do seeder ghi từ <see cref="Authorization.PermissionDefinitions"/>, không tạo từ web admin.
/// </summary>
public class Permission
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    /// <summary>Key duy nhất dùng trong code, ví dụ "customers.create".</summary>
    [Required]
    [MaxLength(100)]
    public string Name { get; set; } = string.Empty;

    /// <summary>Tên hiển thị trên giao diện.</summary>
    [Required]
    [MaxLength(255)]
    public string DisplayName { get; set; } = string.Empty;

    /// <summary>Nhóm hiển thị, ví dụ "Customers".</summary>
    [Required]
    [MaxLength(50)]
    public string Module { get; set; } = string.Empty;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }

    // Navigation
    public ICollection<Role> Roles { get; set; } = new List<Role>();
}
