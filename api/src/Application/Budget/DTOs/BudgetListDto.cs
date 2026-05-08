namespace Api.Src.Application.Budget.DTOs;

public class BudgetListDto
{
    public int Id { get; set; }
    public int CustomerId { get; set; }
    public string CustomerName { get; set; } = string.Empty;
    public int CategoryId { get; set; }
    public string CategoryName { get; set; } = string.Empty;
    public string CategoryGroupName { get; set; } = string.Empty;
    public string PeriodType { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public decimal Spent { get; set; }
    public double UsagePercentage { get; set; }
    public bool IsActive { get; set; }
    public DateTime CreationTime { get; set; }
}
