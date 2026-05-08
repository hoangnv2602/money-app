using Api.Shared.Domain.Entities;

namespace Api.Src.Domain.Entities;

/// <summary>
/// Admin-Role many-to-many relationship
/// </summary>
public class AdminRole : BaseEntity
{
    public int AdminId { get; set; }
    public int RoleId { get; set; }
    
    // Navigation
    public Admin Admin { get; set; } = null!;
    public Role Role { get; set; } = null!;
}
