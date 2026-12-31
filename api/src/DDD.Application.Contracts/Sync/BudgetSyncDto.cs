namespace DDD.Sync;

public class BudgetSyncDto
{
    public string Name { get; set; } = string.Empty;
    public Guid? WalletId { get; set; }
    public Guid? CategoryId { get; set; }
    public List<Guid> ExtraCategoryIds { get; set; } = [];
    public bool IsRemaining { get; set; }
    public decimal Amount { get; set; }
    public string Currency { get; set; } = "VND";
    public int PeriodType { get; set; }
    public DateTime StartDate { get; set; }
    public DateTime EndDate { get; set; }
    public bool IsRecurring { get; set; }
    public bool IsActive { get; set; }
    public DateTime CreatedAt { get; set; }
}
