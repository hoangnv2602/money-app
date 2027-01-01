namespace DDD.Transactions;

public class DebtTotalDto
{
    public string Currency { get; set; } = string.Empty;
    public decimal OwedToMe { get; set; }
    public decimal IOwe { get; set; }
}
