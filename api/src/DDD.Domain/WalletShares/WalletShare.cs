using DDD.Customers;
using DDD.Wallets;

namespace DDD.WalletShares;

/// <summary>
/// Lời mời xem chung một ví, và cũng là quyền truy cập sau khi người được mời đồng ý.
///
/// Từ chối, gỡ người, tự rời ví đều xoá hẳn bản ghi: không còn dòng nào nghĩa là không
/// còn quyền, khỏi phải nhớ lọc theo trạng thái ở từng truy vấn.
/// </summary>
public class WalletShare
{
    public Guid Id { get; set; } = Guid.NewGuid();

    public Guid WalletId { get; set; }
    public Wallet? Wallet { get; set; }

    /// <summary>Email được mời, đã cắt khoảng trắng và viết thường.</summary>
    public string InvitedEmail { get; set; } = string.Empty;

    /// <summary>Tài khoản đã đồng ý; null khi còn chờ trả lời.</summary>
    public Guid? CustomerId { get; set; }
    public Customer? Customer { get; set; }

    public WalletSharePermission Permission { get; set; } = WalletSharePermission.View;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    /// <summary>Null nghĩa là chưa đồng ý, nên chưa có quyền gì.</summary>
    public DateTime? AcceptedAt { get; set; }

    public static string NormalizeEmail(string email) => email.Trim().ToLowerInvariant();
}
