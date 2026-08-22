namespace DDD.Transactions;

/// <summary>
/// Tổng thu/chi của một phạm vi bất kỳ (một ví hoặc mọi ví, một khoảng ngày hoặc toàn bộ
/// lịch sử). Tách khỏi overview vì màn hình sổ giao dịch không bị bó theo tháng.
/// </summary>
public class TransactionTotalsDto
{
    public string Currency { get; set; } = "VND";
    public decimal TotalIncome { get; set; }
    public decimal TotalExpense { get; set; }
    public decimal NetAmount { get; set; }

    /// <summary>Số giao dịch trong phạm vi, gồm cả hai vế chuyển tiền.</summary>
    public int TransactionCount { get; set; }
}
