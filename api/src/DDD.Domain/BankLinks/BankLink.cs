using DDD.Wallets;

namespace DDD.BankLinks;

/// <summary>
/// Ví nhận biến động số dư từ ngân hàng. Người dùng tự nối ngân hàng với SePay rồi dán khoá này vào webhook bên đó,
/// nên app không bao giờ cầm mật khẩu hay quyền chuyển tiền của họ.
/// </summary>
public class BankLink
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid WalletId { get; set; }
    public Wallet? Wallet { get; set; }

    /// <summary>Chỉ lưu bản băm: ai đọc được DB cũng không gửi được giao dịch giả.</summary>
    public string KeyHash { get; set; } = string.Empty;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? LastReceivedAt { get; set; }
}
