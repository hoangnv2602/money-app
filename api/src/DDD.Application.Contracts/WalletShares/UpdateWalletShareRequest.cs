namespace DDD.WalletShares;

public class UpdateWalletShareRequest
{
    /// <summary>1=Chỉ xem, 2=Được ghi giao dịch</summary>
    public int Permission { get; set; }
}
