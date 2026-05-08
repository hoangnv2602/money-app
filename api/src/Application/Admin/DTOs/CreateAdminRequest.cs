using System.ComponentModel.DataAnnotations;

namespace Api.Src.Application.Admin.DTOs;

public class CreateAdminRequest
{
    [Required]
    [EmailAddress]
    [MaxLength(256)]
    public string Email { get; set; } = string.Empty;

    [Required]
    [MinLength(8)]
    [MaxLength(100)]
    public string Password { get; set; } = string.Empty;

    [Required]
    [MaxLength(100)]
    public string FullName { get; set; } = string.Empty;

    [Phone]
    [MaxLength(20)]
    public string? PhoneNumber { get; set; }

    public IEnumerable<int> RoleIds { get; set; } = Enumerable.Empty<int>();
}
