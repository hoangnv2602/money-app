namespace DDD.Wallets;

/// <summary>
/// Tổng số dư của một người dùng. Cố tình KHÔNG gộp thành một con số duy nhất: mỗi ví
/// có loại tiền riêng, cộng thẳng VND với USD là ra số vô nghĩa. Client hiển thị từng
/// dòng theo loại tiền.
/// </summary>
public class WalletSummaryDto
{
    public List<CurrencyTotalDto> Totals { get; set; } = [];

    /// <summary>Số ví bị loại khỏi tổng do bật ExcludeFromTotal.</summary>
    public int ExcludedWalletCount { get; set; }
}
