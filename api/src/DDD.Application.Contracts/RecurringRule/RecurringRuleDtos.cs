namespace DDD.Application.Contracts.RecurringRule;

public class RecurringRuleDto
{
    public Guid Id { get; set; }
    public Guid CustomerId { get; set; }
    public Guid CategoryId { get; set; }
    public string? CategoryName { get; set; }
    public Guid WalletId { get; set; }
    public string? WalletName { get; set; }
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

    /// <summary>Lần cuối job sinh giao dịch cho quy tắc này.</summary>
    public DateTime? LastRunDate { get; set; }

    public DateTime? EndDate { get; set; }
    public bool IsActive { get; set; }
    public DateTime CreatedAt { get; set; }
}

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

public class UpdateRecurringRuleRequest
{
    public string? Description { get; set; }
    public decimal? Amount { get; set; }
    public int? Frequency { get; set; }
    public int? DayOfMonth { get; set; }
    public bool? IsActive { get; set; }
}
