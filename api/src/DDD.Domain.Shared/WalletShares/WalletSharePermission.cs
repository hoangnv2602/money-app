namespace DDD.WalletShares;

/// <summary>Quyền của người được chia sẻ ví. Chủ ví không có bản ghi nào ở đây.</summary>
public enum WalletSharePermission
{
    /// <summary>Chỉ xem số dư và giao dịch.</summary>
    View = 1,

    /// <summary>Xem, ghi giao dịch mới, và sửa/xoá giao dịch do chính mình ghi.</summary>
    Write = 2
}
