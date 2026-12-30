namespace DDD.AdminUsers;

public class UpdateAdminUserRequest
{
    public string? Email { get; set; }

    /// <summary>Bỏ trống hoặc để rỗng thì giữ mật khẩu cũ.</summary>
    public string? Password { get; set; }

    public string? FullName { get; set; }
    public string? PhoneNumber { get; set; }
    public Guid? RoleId { get; set; }
    public bool? IsActive { get; set; }
}
