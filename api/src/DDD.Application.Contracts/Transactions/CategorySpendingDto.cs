namespace DDD.Transactions;

public class CategorySpendingDto
{
    public Guid CategoryId { get; set; }
    public string CategoryName { get; set; } = string.Empty;
    public string? CategoryIcon { get; set; }
    public string? CategoryColor { get; set; }
    public decimal Amount { get; set; }

    /// <summary>Tỷ trọng trên tổng chi của tháng, làm tròn 2 chữ số.</summary>
    public decimal Percent { get; set; }
}
