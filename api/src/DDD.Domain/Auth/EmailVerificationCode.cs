using System.ComponentModel.DataAnnotations;

namespace DDD.Auth;

/// <summary>
/// Mã xác minh đang chờ của một địa chỉ email. Gắn theo email chứ không theo tài khoản vì
/// lúc đăng ký thì chưa có tài khoản nào. Mỗi email một dòng: xin mã mới là mã cũ hết giá trị.
/// </summary>
public class EmailVerificationCode
{
    /// <summary>Luôn ở dạng <see cref="KeyOf"/>.</summary>
    [Key]
    [MaxLength(255)]
    public string Email { get; set; } = string.Empty;

    [Required]
    [MaxLength(255)]
    public string CodeHash { get; set; } = string.Empty;

    public DateTime ExpiresAt { get; set; }

    /// <summary>Số lần đã nhập. Mã chỉ có 6 số nên không giới hạn là dò được.</summary>
    public int Attempts { get; set; }

    public DateTime SentAt { get; set; }

    /// <summary>
    /// Số thư đã gửi kể từ <see cref="WindowStartedAt"/>. Ai cũng đăng ký được bằng email
    /// của người khác, nên không chặn thì đây là công cụ rải thư vào hộp thư người đó.
    /// </summary>
    public int SendCount { get; set; }

    public DateTime WindowStartedAt { get; set; }

    /// <summary>Đổi hoa thường không được tính là email khác, nếu không giới hạn số thư là vô nghĩa.</summary>
    public static string KeyOf(string email) => email.Trim().ToLowerInvariant();
}
