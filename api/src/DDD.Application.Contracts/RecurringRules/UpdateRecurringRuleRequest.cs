namespace DDD.RecurringRules;

public class UpdateRecurringRuleRequest
{
    public string? Description { get; set; }
    public decimal? Amount { get; set; }
    public int? Frequency { get; set; }
    public int? DayOfMonth { get; set; }
    public bool? IsActive { get; set; }
}
