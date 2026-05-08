namespace Api.Src.Application.BudgetTemplate.DTOs;

public class BudgetTemplateDto
{
    public int Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string PeriodType { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public int AlertAt { get; set; }
    public bool IsAlertEnabled { get; set; }
    public bool IsActive { get; set; }
    public DateTime CreationTime { get; set; }
}
