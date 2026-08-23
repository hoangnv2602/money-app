namespace DDD.Wallets;

public class UpdateWalletRequest
{
    public string? Name { get; set; }
    public string? Color { get; set; }
    public string? BankName { get; set; }

    /// <summary>
    /// Null nghĩa là không đổi. Muốn xoá ghi chú thì gửi chuỗi rỗng, không gửi null.
    /// </summary>
    public string? Note { get; set; }

    public decimal? InitialBalance { get; set; }
    public bool? IsDefault { get; set; }
    public bool? IsActive { get; set; }
    public bool? ExcludeFromTotal { get; set; }
}
