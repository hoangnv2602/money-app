namespace Api.Src.Application.BudgetTemplate.DTOs;

public class BudgetTemplateListRequest
{
    public int Page { get; set; } = 1;
    public int PageSize { get; set; } = 10;
    public string? Search { get; set; }
}
