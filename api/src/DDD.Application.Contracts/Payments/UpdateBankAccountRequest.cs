namespace DDD.Payments;

public class UpdateBankAccountRequest
{
    public string BankName { get; set; } = string.Empty;

    /// <summary>Mã ngân hàng sáu số của NAPAS; bỏ trống thì không có mã QR.</summary>
    public string? BankBin { get; set; }

    public string AccountNumber { get; set; } = string.Empty;
    public string AccountName { get; set; } = string.Empty;
    public bool IsEnabled { get; set; }
}
