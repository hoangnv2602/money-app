namespace DDD.Transactions;

public class DebtDto
{
    public string Name { get; set; } = string.Empty;
    public string Currency { get; set; } = string.Empty;

    /// <summary>Dương = họ nợ mình, âm = mình nợ họ, 0 = đã xong.</summary>
    public decimal Net { get; set; }

    public DateTime? DueDate { get; set; }

    /// <summary>Theo ngày ở Việt Nam; âm là đã quá hạn.</summary>
    public int? DaysUntilDue { get; set; }

    public Guid WalletId { get; set; }
}
