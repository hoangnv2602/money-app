using System.ComponentModel.DataAnnotations;

namespace Api.Src.Application.Budget.DTOs;

public class CreateBudgetRequest
{
    [Required]
    public int CustomerId { get; set; }

    [Required]
    public int CategoryId { get; set; }

    [Required]
    [MaxLength(20)]
    public string PeriodType { get; set; } = "MONTHLY";

    [Required]
    [Range(0.01, double.MaxValue)]
    public decimal Amount { get; set; }

    public int AlertAt { get; set; } = 80;
    public bool IsAlertEnabled { get; set; } = true;
}
