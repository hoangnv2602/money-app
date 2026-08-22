using System.ComponentModel.DataAnnotations;
using DDD.Customers;

namespace DDD.Devices;

/// <summary>
/// Một thiết bị mà khách hàng đã đăng nhập. Số thiết bị đang hoạt động cùng lúc bị giới
/// hạn theo gói đăng ký (<c>SubscriptionPlan.MaxDevices</c>).
///
/// Mỗi cặp (khách hàng, <see cref="DeviceId"/>) chỉ có **một** dòng và tồn tại mãi: đăng
/// xuất là đặt <see cref="RevokedAt"/>, đăng nhập lại trên đúng thiết bị đó thì xoá dấu
/// thu hồi trên chính dòng cũ. Tạo dòng mới mỗi lần đăng nhập sẽ khiến người dùng cài lại
/// app vài lần là hết hạn mức dù chỉ có một cái điện thoại.
/// </summary>
public class CustomerDevice
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    public Guid CustomerId { get; set; }
    public Customer? Customer { get; set; }

    /// <summary>
    /// Id do client sinh và giữ nguyên qua các lần đăng nhập (app lưu trong máy).
    /// Không phải id phần cứng: iOS/Android không cho đọc, và định danh phần cứng thì
    /// không xoá được khi người dùng muốn dứt khỏi thiết bị cũ.
    /// </summary>
    [Required]
    [MaxLength(128)]
    public string DeviceId { get; set; } = string.Empty;

    /// <summary>Tên cho người đọc, hiện trong danh sách thiết bị. Ví dụ "Android 13".</summary>
    [MaxLength(100)]
    public string? DeviceName { get; set; }

    /// <summary>android, ios, web, macos, windows, linux.</summary>
    [MaxLength(20)]
    public string? Platform { get; set; }

    /// <summary>
    /// Token nhận push của Firebase. Token này **xoay vòng** ngoài luồng đăng nhập
    /// (cài lại app, xoá dữ liệu, Firebase tự làm mới), nên app phải cập nhật được bằng
    /// endpoint riêng chứ không chỉ lúc đăng nhập.
    /// </summary>
    [MaxLength(4096)]
    public string? FcmToken { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    /// <summary>
    /// Lần cuối thiết bị này còn hoạt động (đăng nhập hoặc làm mới token). Dùng để người
    /// dùng biết nên đăng xuất thiết bị nào khi đã đầy hạn mức.
    /// </summary>
    public DateTime LastSeenAt { get; set; } = DateTime.UtcNow;

    /// <summary>Có giá trị nghĩa là thiết bị đã bị đăng xuất và không còn chiếm hạn mức.</summary>
    public DateTime? RevokedAt { get; set; }

    public bool IsActive => RevokedAt == null;
}
