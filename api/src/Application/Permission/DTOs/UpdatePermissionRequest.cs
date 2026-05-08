using System.ComponentModel.DataAnnotations;

namespace Api.Src.Application.Permission.DTOs;

public class UpdatePermissionRequest
{
    [MaxLength(100)]
    public string? Name { get; set; }

    [MaxLength(500)]
    public string? Description { get; set; }
}
