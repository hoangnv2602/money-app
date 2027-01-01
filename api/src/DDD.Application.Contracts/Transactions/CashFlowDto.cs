namespace DDD.Transactions;

public class CashFlowDto
{
    public string Currency { get; set; } = string.Empty;
    public List<CashFlowPeriodDto> Periods { get; set; } = [];

    /// <summary>Trung bình từ kỳ đầu tiên có phát sinh tới kỳ đang diễn ra. Kỳ chưa tới không kéo con số xuống.</summary>
    public decimal AverageIncome { get; set; }
    public decimal AverageExpense { get; set; }
}
