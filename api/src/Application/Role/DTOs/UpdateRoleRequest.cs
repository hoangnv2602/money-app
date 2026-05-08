using System.ComponentModel.DataAnnotations;

namespace Api.Src.Application.Role.DTOs;

public class UpdateRoleRequest
{
    [MaxLength(100)]
    public string? Name { get; set; }

    [MaxLength(500)]
    public string? Description { get; set; }

    public bool? IsDefault { get; set; }
    public bool? IsActive { get; set; }
}
