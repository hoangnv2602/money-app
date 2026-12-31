namespace DDD.Transactions;

public class TransactionSearchTotalsDto
{
    public int TransactionCount { get; set; }
    public List<CurrencyTotalsDto> Totals { get; set; } = [];

    /// <summary>
    /// Trong kết quả có chuyển ví, điều chỉnh số dư hoặc khoản không tính vào báo cáo: những dòng
    /// này không nằm trong <see cref="Totals"/> nên màn hình phải nói ra.
    /// </summary>
    public bool HasUncounted { get; set; }
}
