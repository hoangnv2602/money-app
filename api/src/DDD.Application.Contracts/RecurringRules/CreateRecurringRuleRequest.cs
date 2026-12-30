using DDD.Transactions;

namespace DDD.RecurringRules;

public class CreateRecurringRuleRequest
{
    public Guid CategoryId { get; set; }

    /// <summary>Bỏ trống thì dùng ví mặc định của người dùng.</summary>
    public Guid? WalletId { get; set; }

    public string Description { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public int TransactionType { get; set; }

    /// <summary>1=Daily, 2=Weekly, 3=BiWeekly, 4=Monthly, 5=Quarterly, 6=Yearly</summary>
    public int Frequency { get; set; } = 4;

    /// <summary>Ngày trong tháng (1-31) cho chu kỳ tháng/quý/năm. Bỏ trống thì lấy theo StartDate.</summary>
    public int? DayOfMonth { get; set; }

    public DateTime StartDate { get; set; }
    public DateTime? EndDate { get; set; }
}
