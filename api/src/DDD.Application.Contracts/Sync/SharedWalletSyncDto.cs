namespace DDD.Sync;

/// <summary>Một ví người khác đang chia sẻ cho mình.</summary>
public class SharedWalletSyncDto
{
    public Guid WalletId { get; set; }
    public Guid OwnerId { get; set; }
    public string OwnerName { get; set; } = string.Empty;

    /// <summary>1=Chỉ xem, 2=Được ghi giao dịch</summary>
    public int Permission { get; set; }
}
