using System.ComponentModel.DataAnnotations;

namespace Api.Src.Application.Admin.DTOs;

public class UpdateAdminRequest
{
    [MaxLength(100)]
    public string? FullName { get; set; }

    [Phone]
    [MaxLength(20)]
    public string? PhoneNumber { get; set; }

    public bool? IsActive { get; set; }
    public IEnumerable<int>? RoleIds { get; set; }
}
