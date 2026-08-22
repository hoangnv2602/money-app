using DDD.Transactions;

namespace DDD.Sync;

public class TransactionSyncDto
{
    public Guid WalletId { get; set; }
    public Guid? CategoryId { get; set; }
    public string Description { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public int TransactionType { get; set; }
    public DateTime TransactionDate { get; set; }
    public string? Note { get; set; }
    public Guid? TransferGroupId { get; set; }
    public Guid? CounterWalletId { get; set; }
    public bool IsRecurring { get; set; }
    public DateTime CreatedAt { get; set; }
}
