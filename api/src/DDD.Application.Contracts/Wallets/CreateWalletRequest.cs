namespace DDD.Wallets;

public class CreateWalletRequest
{
    /// <summary>
    /// Id do client sinh, dùng khi tạo bản ghi lúc không có mạng.
    ///
    /// Bỏ trống thì server tự sinh như trước. Gửi lên mà id đã tồn tại thì server trả
    /// lại chính bản ghi đó thay vì báo lỗi — hàng đợi ngoại tuyến có thể gửi lại cùng
    /// một thao tác (mạng chập chờn, app bị kill giữa chừng), gửi hai lần phải ra một
    /// bản ghi chứ không phải hai.
    /// </summary>
    public Guid? Id { get; set; }

    public string Name { get; set; } = string.Empty;
    public string Currency { get; set; } = "VND";
    public string Color { get; set; } = "#2563EB";
    public int WalletType { get; set; } = 1;
    public string? BankName { get; set; }
    public string? Note { get; set; }

    /// <summary>Số tiền đang có trong ví tại thời điểm tạo.</summary>
    public decimal InitialBalance { get; set; } = 0;

    public bool IsDefault { get; set; }
    public bool ExcludeFromTotal { get; set; }

    /// <summary>
    /// Bỏ trống hoặc &lt;= 0 nghĩa là ví thường, không theo dõi tiến độ mục tiêu.
    /// </summary>
    public decimal? TargetAmount { get; set; }

    public DateTime? TargetDate { get; set; }
}
