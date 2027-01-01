namespace DDD.Transactions;

public class ReportMemberDto
{
    /// <summary>Null là chính người đang xem.</summary>
    public string? Name { get; set; }
    public decimal Income { get; set; }
    public decimal Expense { get; set; }
}
