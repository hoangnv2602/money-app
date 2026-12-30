namespace DDD.WalletShares;

public class CreateWalletShareRequest
{
    public string Email { get; set; } = string.Empty;

    /// <summary>1=Chỉ xem, 2=Được ghi giao dịch</summary>
    public int Permission { get; set; }
}
