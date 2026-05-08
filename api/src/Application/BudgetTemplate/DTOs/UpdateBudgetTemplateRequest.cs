using System.ComponentModel.DataAnnotations;

namespace Api.Src.Application.BudgetTemplate.DTOs;

public class UpdateBudgetTemplateRequest
{
    [MaxLength(100)]
    public string? Name { get; set; }

    [MaxLength(20)]
    public string? PeriodType { get; set; }

    [Range(0.01, double.MaxValue)]
    public decimal? Amount { get; set; }

    [Range(1, 100)]
    public int? AlertAt { get; set; }

    public bool? IsAlertEnabled { get; set; }

    public bool? IsActive { get; set; }
}
