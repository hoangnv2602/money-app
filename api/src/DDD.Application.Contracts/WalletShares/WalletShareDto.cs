namespace DDD.WalletShares;

/// <summary>Một người trong danh sách chia sẻ, nhìn từ phía chủ ví.</summary>
public class WalletShareDto
{
    public Guid Id { get; set; }
    public Guid WalletId { get; set; }
    public string Email { get; set; } = string.Empty;

    /// <summary>
    /// Chỉ có sau khi người đó đồng ý. Trả tên sớm hơn là chủ ví dò được email nào đã có
    /// tài khoản.
    /// </summary>
    public string? Name { get; set; }

    /// <summary>1=Chỉ xem, 2=Được ghi giao dịch</summary>
    public int Permission { get; set; }
    public bool IsAccepted { get; set; }
    public DateTime CreatedAt { get; set; }
}
