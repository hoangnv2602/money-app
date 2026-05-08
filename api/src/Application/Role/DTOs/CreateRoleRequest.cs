using System.ComponentModel.DataAnnotations;

namespace Api.Src.Application.Role.DTOs;

public class CreateRoleRequest
{
    [Required]
    [MaxLength(100)]
    public string Name { get; set; } = string.Empty;

    [Required]
    [MaxLength(100)]
    public string Code { get; set; } = string.Empty;

    [MaxLength(500)]
    public string Description { get; set; } = string.Empty;

    public bool IsDefault { get; set; } = false;
    public bool IsActive { get; set; } = true;
}
