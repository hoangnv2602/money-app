using System.ComponentModel.DataAnnotations;
using DDD.Customers;

namespace DDD.Auth;

/// <summary>
/// Mã xác minh email đang chờ của một tài khoản. Mỗi tài khoản tối đa một dòng: xin mã mới
/// là mã cũ hết giá trị.
/// </summary>
public class EmailVerificationCode
{
    [Key]
    public Guid CustomerId { get; set; }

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

    public Customer? Customer { get; set; }
}
