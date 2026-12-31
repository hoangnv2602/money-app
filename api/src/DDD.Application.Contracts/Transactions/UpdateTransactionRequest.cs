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

    /// <summary>Null = không đổi, chuỗi rỗng = xoá tên.</summary>
    public string? Counterparty { get; set; }

    /// <summary>Null = không đổi, <see cref="DateTime.MinValue"/> = bỏ hạn trả.</summary>
    public DateTime? DueDate { get; set; }

    public bool? ExcludeFromReport { get; set; }

    /// <summary>Null = không đổi, <see cref="Guid.Empty"/> = bỏ khỏi sự kiện.</summary>
    public Guid? EventId { get; set; }
}
