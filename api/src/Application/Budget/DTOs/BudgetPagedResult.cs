namespace Api.Src.Application.Budget.DTOs;

public class BudgetPagedResult
{
    public IEnumerable<BudgetListDto> Budgets { get; set; } = Enumerable.Empty<BudgetListDto>();
    public int Total { get; set; }
    public int Page { get; set; }
    public int PageSize { get; set; }
}
