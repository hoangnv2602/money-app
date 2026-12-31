namespace DDD.Transactions;

/// <summary>Trường bỏ trống là không lọc theo nó.</summary>
public class SearchTransactionsRequest
{
    /// <summary>Bỏ trống = mọi ví của mình, không gồm ví người khác chia sẻ.</summary>
    public Guid? WalletId { get; set; }

    public Guid? EventId { get; set; }

    /// <summary>Tìm cả ở các danh mục con.</summary>
    public Guid? CategoryId { get; set; }

    /// <summary>income, expense, debt hoặc transfer.</summary>
    public string? Type { get; set; }

    public string? Keyword { get; set; }
    public decimal? MinAmount { get; set; }
    public decimal? MaxAmount { get; set; }
    public DateTime? StartDate { get; set; }
    public DateTime? EndDate { get; set; }
}
