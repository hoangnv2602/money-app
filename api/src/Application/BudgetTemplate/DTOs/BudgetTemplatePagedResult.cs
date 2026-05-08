namespace Api.Src.Application.BudgetTemplate.DTOs;

public class BudgetTemplatePagedResult
{
    public IEnumerable<BudgetTemplateDto> Budgets { get; set; } = Enumerable.Empty<BudgetTemplateDto>();
    public int Total { get; set; }
    public int Page { get; set; }
    public int PageSize { get; set; }
}
