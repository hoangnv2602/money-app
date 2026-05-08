using Api.Shared.Domain.Entities;

namespace Api.Src.Domain.Entities;

/// <summary>
/// Role entity - groups permissions together
/// </summary>
public class Role : BaseEntity
{
    public string Name { get; set; } = string.Empty;
    public string Code { get; set; } = string.Empty;  // e.g., "super_admin", "content_manager"
    public string Description { get; set; } = string.Empty;
    public bool IsDefault { get; set; }  // Default role assigned to new admins
    public bool IsActive { get; set; } = true;
    
    // Navigation
    public ICollection<RolePermission> RolePermissions { get; set; } = new List<RolePermission>();
    public ICollection<AdminRole> AdminRoles { get; set; } = new List<AdminRole>();
}
