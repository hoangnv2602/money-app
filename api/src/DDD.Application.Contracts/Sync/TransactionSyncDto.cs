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
    public string? Counterparty { get; set; }
    public DateTime? DueDate { get; set; }
    public bool ExcludeFromReport { get; set; }
    public Guid? EventId { get; set; }
    public IReadOnlyList<Guid> PhotoIds { get; set; } = [];
    public Guid? TransferGroupId { get; set; }
    public Guid? CounterWalletId { get; set; }
    public bool IsRecurring { get; set; }

    /// <summary>Tên người ghi trong ví dùng chung; null khi do chính người đang xem ghi.</summary>
    public string? CreatedByName { get; set; }

    public DateTime CreatedAt { get; set; }
}
