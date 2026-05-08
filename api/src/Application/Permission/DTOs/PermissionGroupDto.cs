namespace Api.Src.Application.Permission.DTOs;

public class PermissionGroupDto
{
    public string Category { get; set; } = string.Empty;
    public IEnumerable<PermissionDto> Permissions { get; set; } = Enumerable.Empty<PermissionDto>();
}
