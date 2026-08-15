namespace DDD.Application.Contracts.Budget;

public class BudgetDto
{
    public Guid Id { get; set; }
    public Guid BookId { get; set; }
    public string Name { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public decimal SpentAmount { get; set; }
    public int Month { get; set; }
    public int Year { get; set; }
    public Guid? CategoryId { get; set; }
    public string? CategoryName { get; set; }
    public bool IsActive { get; set; }
    public DateTime CreatedAt { get; set; }
}

public class CreateBudgetRequest
{
    public Guid BookId { get; set; }
    public string Name { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public int Month { get; set; }
    public int Year { get; set; }
    public Guid? CategoryId { get; set; }
}

public class UpdateBudgetRequest
{
    public string? Name { get; set; }
    public decimal? Amount { get; set; }
    public Guid? CategoryId { get; set; }
    public bool? IsActive { get; set; }
}