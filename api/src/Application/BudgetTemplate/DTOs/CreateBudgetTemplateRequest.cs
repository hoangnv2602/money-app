using System.ComponentModel.DataAnnotations;

namespace Api.Src.Application.BudgetTemplate.DTOs;

public class CreateBudgetTemplateRequest
{
    [Required]
    [MaxLength(100)]
    public string Name { get; set; } = string.Empty;

    [Required]
    [MaxLength(20)]
    public string PeriodType { get; set; } = "MONTHLY";

    [Required]
    [Range(0.01, double.MaxValue)]
    public decimal Amount { get; set; }

    [Range(1, 100)]
    public int AlertAt { get; set; } = 80;

    public bool IsAlertEnabled { get; set; } = true;
}
