namespace DDD.BankLinks;

public class BankTransactionDto
{
    public Guid Id { get; set; }
    public Guid WalletId { get; set; }
    public string WalletName { get; set; } = string.Empty;
    public string BankName { get; set; } = string.Empty;
    public bool IsIncome { get; set; }

    /// <summary>Luôn là VND: chỉ ví VND mới liên kết được.</summary>
    public decimal Amount { get; set; }

    public DateTime OccurredAt { get; set; }
    public string Content { get; set; } = string.Empty;
}
