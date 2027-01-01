using System.ComponentModel.DataAnnotations;
using DDD.Auth;
using DDD.Subscriptions;
using DDD.Wallets;

namespace DDD.Customers;

public class Customer
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    [Required]
    [MaxLength(255)]
    public string Email { get; set; } = string.Empty;

    [Required]
    [MaxLength(255)]
    public string PasswordHash { get; set; } = string.Empty;

    [Required]
    [MaxLength(100)]
    public string FullName { get; set; } = string.Empty;

    [MaxLength(20)]
    public string? PhoneNumber { get; set; }

    [MaxLength(255)]
    public string? AvatarUrl { get; set; }

    [MaxLength(500)]
    public string? Address { get; set; }

    public DateTime? DateOfBirth { get; set; }

    public DateTime? LastLoginAt { get; set; }

    public bool IsActive { get; set; } = true;
    public bool EmailVerified { get; set; } = false;

    /// <summary>
    /// Múi giờ máy của người dùng báo lần gần nhất, tên IANA. Null thì coi như giờ Việt Nam. Dùng cho việc chạy
    /// nền; trong một request thì lấy từ chính request đó.
    /// </summary>
    [MaxLength(64)]
    public string? TimeZone { get; set; }

    /// <summary>"vi" hoặc "en", client báo lần gần nhất. Cho thông báo và email; null thì coi như tiếng Việt.</summary>
    [MaxLength(8)]
    public string? Language { get; set; }

    /// <summary>Lúc đồng ý gửi dữ liệu cho dịch vụ AI; null là chưa đồng ý hoặc đã rút lại.</summary>
    public DateTime? AiConsentAt { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }

    // Navigation
    public ICollection<Wallet> Wallets { get; set; } = new List<Wallet>();
    public ICollection<Subscription> Subscriptions { get; set; } = new List<Subscription>();
    public ICollection<RefreshToken> RefreshTokens { get; set; } = new List<RefreshToken>();
}
