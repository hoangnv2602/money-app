namespace Api.Src.Application.Admin.DTOs;

public class AdminListDto
{
    public int Id { get; set; }
    public string Email { get; set; } = string.Empty;
    public string FullName { get; set; } = string.Empty;
    public string? AvatarUrl { get; set; }
    public string? PhoneNumber { get; set; }
    public bool IsEmailVerified { get; set; }
    public bool IsActive { get; set; }
    public int RoleCount { get; set; }
    public DateTime CreationTime { get; set; }
}
