namespace DDD.Roles;

public class UpdateRoleRequest
{
    public string? Name { get; set; }
    public string? Description { get; set; }
    public string? Type { get; set; }
    public List<Guid>? PermissionIds { get; set; }
}
