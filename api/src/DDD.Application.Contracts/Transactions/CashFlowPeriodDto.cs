namespace DDD.Transactions;

public class CashFlowPeriodDto
{
    public DateOnly From { get; set; }

    /// <summary>Ngày cuối của kỳ, gồm cả ngày này.</summary>
    public DateOnly To { get; set; }

    public decimal Income { get; set; }
    public decimal Expense { get; set; }
}
