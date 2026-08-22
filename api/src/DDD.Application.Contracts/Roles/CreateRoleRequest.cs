namespace DDD.Roles;

public class CreateRoleRequest
{
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }

    /// <summary>RoleType.All (toàn quyền) hoặc RoleType.Custom (theo permission được gán).</summary>
    public string Type { get; set; } = RoleType.Custom;

    public List<Guid> PermissionIds { get; set; } = [];
}
