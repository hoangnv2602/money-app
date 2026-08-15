namespace DDD.Application.Contracts.RecurringRule;

public class RecurringRuleDto
{
    public Guid Id { get; set; }
    public Guid CustomerId { get; set; }
    public Guid CategoryId { get; set; }
    public Guid? WalletId { get; set; }
    public string Description { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public int TransactionType { get; set; }
    public int FrequencyDays { get; set; }
    public DateTime NextRunDate { get; set; }
    public DateTime? EndDate { get; set; }
    public bool IsActive { get; set; }
    public DateTime CreatedAt { get; set; }
}

public class CreateRecurringRuleRequest
{
    public Guid CategoryId { get; set; }
    public Guid? WalletId { get; set; }
    public string Description { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public int TransactionType { get; set; }
    public int FrequencyDays { get; set; } = 30;
    public DateTime StartDate { get; set; }
    public DateTime? EndDate { get; set; }
    public int? DayOfMonth { get; set; }
}

public class UpdateRecurringRuleRequest
{
    public string? Description { get; set; }
    public decimal? Amount { get; set; }
    public int? FrequencyDays { get; set; }
    public bool? IsActive { get; set; }
}