using System.ComponentModel.DataAnnotations;
using DDD.AdminUsers;
using DDD.Permissions;

namespace DDD.Roles;

public class Role
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    [Required]
    [MaxLength(50)]
    public string Name { get; set; } = string.Empty;

    [MaxLength(255)]
    public string? Description { get; set; }

    /// <summary>
    /// <see cref="RoleType.All"/>: bỏ qua mọi kiểm tra quyền.
    /// <see cref="RoleType.Custom"/>: chỉ có những quyền trong <see cref="Permissions"/>.
    /// </summary>
    [Required]
    [MaxLength(20)]
    public string Type { get; set; } = RoleType.Custom;

    public bool IsAllAccess => Type == RoleType.All;

    public bool IsActive { get; set; } = true;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }

    // Navigation
    public ICollection<Permission> Permissions { get; set; } = new List<Permission>();
    public ICollection<Admin> Admins { get; set; } = new List<Admin>();
}
