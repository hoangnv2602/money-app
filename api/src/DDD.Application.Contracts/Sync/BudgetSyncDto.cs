namespace DDD.Sync;

public class BudgetSyncDto
{
    public string Name { get; set; } = string.Empty;
    public Guid? WalletId { get; set; }
    public Guid? CategoryId { get; set; }
    public decimal Amount { get; set; }
    public string Currency { get; set; } = "VND";
    public int Month { get; set; }
    public int Year { get; set; }
    public bool IsActive { get; set; }
    public DateTime CreatedAt { get; set; }
}
