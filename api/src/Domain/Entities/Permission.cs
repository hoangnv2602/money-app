using Api.Shared.Domain.Entities;

namespace Api.Src.Domain.Entities;

/// <summary>
/// Permission entity - defines what actions can be performed
/// </summary>
public class Permission : BaseEntity
{
    public string Name { get; set; } = string.Empty;
    public string Code { get; set; } = string.Empty;  // e.g., "users.view", "users.create"
    public string Description { get; set; } = string.Empty;
    public string Category { get; set; } = string.Empty; // e.g., "User Management", "Wallet Management"
    
    // Navigation
    public ICollection<RolePermission> RolePermissions { get; set; } = new List<RolePermission>();
}
