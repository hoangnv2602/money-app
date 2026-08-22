namespace DDD.Budgets;

public class UpdateBudgetRequest
{
    public string? Name { get; set; }
    public decimal? Amount { get; set; }
    public bool? IsActive { get; set; }
}
