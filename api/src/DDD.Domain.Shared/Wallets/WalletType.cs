namespace DDD.Wallets;

/// <summary>
/// Loại ví. Lưu xuống DB dưới dạng int — chỉ được thêm giá trị mới.
/// </summary>
public enum WalletType
{
    Cash = 1,
    Bank = 2,
    EWallet = 3,
    Savings = 4,
    Credit = 5
}
