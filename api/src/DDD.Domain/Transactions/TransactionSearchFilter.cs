namespace DDD.Transactions;

/// <summary>Điều kiện tìm giao dịch của một người. Trường null là không lọc theo nó.</summary>
public record TransactionSearchFilter(Guid CustomerId)
{
    public Guid? WalletId { get; init; }
    public Guid? EventId { get; init; }

    /// <summary>Gồm cả các danh mục con của nó.</summary>
    public Guid? CategoryId { get; init; }

    public IReadOnlyCollection<TransactionType>? Types { get; init; }
    public decimal? MinAmount { get; init; }
    public decimal? MaxAmount { get; init; }
    public DateTime? StartDate { get; init; }
    public DateTime? EndDate { get; init; }

    /// <summary>Tìm trong những chữ hiện trên một dòng giao dịch; gõ không dấu vẫn ra chữ có dấu.</summary>
    public string? Keyword { get; init; }
}
