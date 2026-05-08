namespace Api.Src.Application.Role.DTOs;

public class RoleListDto
{
    public int Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string Code { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public bool IsDefault { get; set; }
    public bool IsActive { get; set; }
    public int PermissionCount { get; set; }
    public DateTime CreationTime { get; set; }
}
