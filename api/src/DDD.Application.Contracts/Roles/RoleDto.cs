namespace DDD.Roles;

public class RoleDto
{
    public Guid Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }

    /// <summary>RoleType.All hoặc RoleType.Custom — UI dùng để phân biệt vai trò toàn quyền.</summary>
    public string Type { get; set; } = RoleType.Custom;

    /// <summary>Tiện ích cho UI — suy ra từ <see cref="Type"/>.</summary>
    public bool IsAllAccess { get; set; }

    public bool IsActive { get; set; }
    public List<RolePermissionDto> Permissions { get; set; } = [];
    public DateTime CreatedAt { get; set; }
    public DateTime? UpdatedAt { get; set; }
}
