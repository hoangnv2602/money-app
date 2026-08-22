using DDD.Transactions;

namespace DDD.Sync;

public class CategorySyncDto
{
    public string Name { get; set; } = string.Empty;
    public string? CategoryGroupName { get; set; }
    public string Icon { get; set; } = "category";
    public string Color { get; set; } = "#2563EB";
    public int TransactionType { get; set; }
    public bool IsActive { get; set; }
    public DateTime CreatedAt { get; set; }
}
