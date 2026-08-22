using System.ComponentModel.DataAnnotations;
using DDD.AdminUsers;
using DDD.Customers;

namespace DDD.Auth;

/// <summary>
/// Vé đặt lại mật khẩu dùng một lần. Lưu bằng email vì cả Admin lẫn Customer đều
/// dùng chung luồng quên mật khẩu nhưng nằm ở hai bảng khác nhau — nên phải kèm
/// <see cref="UserType"/>, không thì một email tồn tại ở cả hai bảng sẽ đổi nhầm tài khoản.
/// Chỉ lưu hash của token — lộ DB cũng không đổi được mật khẩu ai.
/// </summary>
public class PasswordResetToken
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    [Required]
    [MaxLength(255)]
    public string Email { get; set; } = string.Empty;

    /// <summary>Vé này thuộc bảng Admins hay Customers.</summary>
    public AccountType UserType { get; set; }

    [Required]
    [MaxLength(128)]
    public string TokenHash { get; set; } = string.Empty;

    public DateTime ExpiresAt { get; set; }

    public DateTime? UsedAt { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public bool IsUsable(DateTime now) => UsedAt == null && ExpiresAt > now;
}
