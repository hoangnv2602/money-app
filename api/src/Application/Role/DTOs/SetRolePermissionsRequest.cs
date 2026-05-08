using System.ComponentModel.DataAnnotations;

namespace Api.Src.Application.Role.DTOs;

public class SetRolePermissionsRequest
{
    [Required]
    public int RoleId { get; set; }

    [Required]
    public IEnumerable<int> PermissionIds { get; set; } = Enumerable.Empty<int>();
}
