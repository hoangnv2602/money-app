namespace DDD.Payments;

public class BankAccountDto
{
    public string BankName { get; set; } = string.Empty;
    public string AccountNumber { get; set; } = string.Empty;
    public string AccountName { get; set; } = string.Empty;
    public bool IsEnabled { get; set; }

    /// <summary>Null khi chưa cấu hình lần nào.</summary>
    public DateTime? UpdatedAt { get; set; }
}
