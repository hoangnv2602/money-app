using System.ComponentModel.DataAnnotations;

namespace DDD.Domain.Entities;

/// <summary>
/// Vé đặt lại mật khẩu dùng một lần. Lưu bằng email vì cả Admin lẫn Customer đều
/// dùng chung luồng quên mật khẩu nhưng nằm ở hai bảng khác nhau.
/// Chỉ lưu hash của token — lộ DB cũng không đổi được mật khẩu ai.
/// </summary>
public class PasswordResetToken
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    [Required]
    [MaxLength(255)]
    public string Email { get; set; } = string.Empty;

    [Required]
    [MaxLength(128)]
    public string TokenHash { get; set; } = string.Empty;

    public DateTime ExpiresAt { get; set; }

    public DateTime? UsedAt { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public bool IsUsable(DateTime now) => UsedAt == null && ExpiresAt > now;
}
