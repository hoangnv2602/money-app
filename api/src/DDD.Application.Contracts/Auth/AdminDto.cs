namespace DDD.Auth;

public class AdminDto
{
    public Guid Id { get; set; }
    public string Email { get; set; } = string.Empty;
    public string FullName { get; set; } = string.Empty;
    public string? PhoneNumber { get; set; }
    public string? AvatarUrl { get; set; }
    public string RoleName { get; set; } = string.Empty;
    public Guid? RoleId { get; set; }
    public bool IsAllAccess { get; set; }

    /// <summary>Để trang quản trị ẩn mục không vào được; việc chặn thật vẫn ở server.</summary>
    public List<string> Permissions { get; set; } = [];
}
