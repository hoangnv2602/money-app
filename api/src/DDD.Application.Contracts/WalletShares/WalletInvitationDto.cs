namespace DDD.WalletShares;

/// <summary>Lời mời đang chờ, nhìn từ phía người được mời.</summary>
public class WalletInvitationDto
{
    public Guid Id { get; set; }
    public string WalletName { get; set; } = string.Empty;
    public string OwnerName { get; set; } = string.Empty;
    public string OwnerEmail { get; set; } = string.Empty;

    /// <summary>1=Chỉ xem, 2=Được ghi giao dịch</summary>
    public int Permission { get; set; }
    public DateTime CreatedAt { get; set; }
}
