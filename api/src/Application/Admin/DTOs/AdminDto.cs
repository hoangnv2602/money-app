namespace Api.Src.Application.Admin.DTOs;

public class AdminDto
{
    public int Id { get; set; }
    public string Email { get; set; } = string.Empty;
    public string FullName { get; set; } = string.Empty;
    public string? AvatarUrl { get; set; }
    public string? PhoneNumber { get; set; }
    public bool IsEmailVerified { get; set; }
    public bool IsActive { get; set; }
    public DateTime CreationTime { get; set; }
    public IEnumerable<RoleDto> Roles { get; set; } = Enumerable.Empty<RoleDto>();
}
