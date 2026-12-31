namespace DDD.RecurringRules;

public class UpdateRecurringRuleRequest
{
    public string? Description { get; set; }
    public decimal? Amount { get; set; }
    public int? Frequency { get; set; }
    public int? DayOfMonth { get; set; }
    public bool? IsActive { get; set; }

    /// <summary>Bỏ qua kỳ hoá đơn có hạn này mà không ghi giao dịch. Kỳ đó đã qua rồi thì không đổi gì.</summary>
    public DateTime? SkipDueDate { get; set; }
}
