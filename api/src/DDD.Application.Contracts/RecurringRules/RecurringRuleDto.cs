using DDD.Transactions;

namespace DDD.RecurringRules;

public class RecurringRuleDto
{
    public Guid Id { get; set; }
    public Guid CustomerId { get; set; }
    public Guid CategoryId { get; set; }
    public string? CategoryName { get; set; }
    public Guid WalletId { get; set; }
    public string? WalletName { get; set; }
    public string? WalletCurrency { get; set; }
    public string Description { get; set; } = string.Empty;
    public decimal Amount { get; set; }

    /// <summary>1=Income, 2=Expense, 3=Debt</summary>
    public int TransactionType { get; set; }
    public string TransactionTypeName { get; set; } = string.Empty;

    /// <summary>1=Daily, 2=Weekly, 3=BiWeekly, 4=Monthly, 5=Quarterly, 6=Yearly</summary>
    public int Frequency { get; set; }
    public string FrequencyName { get; set; } = string.Empty;

    /// <summary>Mốc ngày trong tháng, chỉ có với chu kỳ tháng/quý/năm.</summary>
    public int? DayOfMonth { get; set; }

    public DateTime NextRunDate { get; set; }

    /// <summary>Số ngày từ hôm nay tới <see cref="NextRunDate"/> theo giờ Việt Nam, âm là đã quá hạn.</summary>
    public int DaysUntilNextRun { get; set; }

    /// <summary>Lần cuối job sinh giao dịch cho quy tắc này.</summary>
    public DateTime? LastRunDate { get; set; }

    public DateTime? EndDate { get; set; }

    /// <summary>Hoá đơn: chờ người dùng trả, không tự ghi giao dịch.</summary>
    public bool IsBill { get; set; }
    public bool IsActive { get; set; }
    public DateTime CreatedAt { get; set; }
}
