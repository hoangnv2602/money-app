using System.ComponentModel.DataAnnotations;
using DDD.Customers;
using DDD.Devices;

namespace DDD.Auth;

/// <summary>
/// Phiên đăng nhập dài hạn của app mobile. Chỉ lưu hash của token — lộ DB thì kẻ tấn công
/// vẫn không có chuỗi thật để đổi lấy access token.
/// </summary>
public class RefreshToken
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    public Guid CustomerId { get; set; }
    public Customer? Customer { get; set; }

    /// <summary>SHA-256 (hex) của token gốc. Token gốc chỉ tồn tại trong response trả về client.</summary>
    [Required]
    [MaxLength(128)]
    public string TokenHash { get; set; } = string.Empty;

    public DateTime ExpiresAt { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime? RevokedAt { get; set; }

    /// <summary>
    /// Thiết bị đã đổi lấy vé này. Thu hồi thiết bị phải thu hồi luôn vé của nó, nếu
    /// không thì thiết bị bị "đăng xuất" vẫn tự làm mới token và sống tiếp.
    ///
    /// Nullable vì các vé cấp trước khi có bảng thiết bị không gắn với thiết bị nào.
    /// </summary>
    public Guid? CustomerDeviceId { get; set; }
    public CustomerDevice? CustomerDevice { get; set; }

    [MaxLength(50)]
    public string? DeviceInfo { get; set; }

    [MaxLength(50)]
    public string? IpAddress { get; set; }

    public bool IsUsable(DateTime now) => RevokedAt == null && ExpiresAt > now;
}
