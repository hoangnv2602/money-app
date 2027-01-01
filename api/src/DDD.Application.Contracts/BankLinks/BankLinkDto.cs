namespace DDD.BankLinks;

public class BankLinkDto
{
    public Guid WalletId { get; set; }
    public string WalletName { get; set; } = string.Empty;

    /// <summary>Null là chưa nhận được gì, để người dùng biết phần cài đặt bên SePay đã chạy chưa.</summary>
    public DateTime? LastReceivedAt { get; set; }

    /// <summary>Khoá để dán vào SePay. Chỉ có ngay lúc vừa tạo, sau đó không xem lại được.</summary>
    public string? Key { get; set; }
}
