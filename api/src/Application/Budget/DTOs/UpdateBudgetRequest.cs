using System.ComponentModel.DataAnnotations;

namespace Api.Src.Application.Budget.DTOs;

public class UpdateBudgetRequest
{
    [Range(0.01, double.MaxValue)]
    public decimal? Amount { get; set; }

    public int? AlertAt { get; set; }
    public bool? IsAlertEnabled { get; set; }
    public bool? IsActive { get; set; }
}
