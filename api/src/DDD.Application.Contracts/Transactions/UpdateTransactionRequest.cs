namespace DDD.Transactions;

public class UpdateTransactionRequest
{
    public Guid? WalletId { get; set; }
    public Guid? CategoryId { get; set; }
    public string? Description { get; set; }
    public decimal? Amount { get; set; }
    public int? TransactionType { get; set; }
    public DateTime? TransactionDate { get; set; }
    public string? Note { get; set; }
}
