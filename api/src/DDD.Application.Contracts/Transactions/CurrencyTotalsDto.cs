namespace DDD.Transactions;

/// <summary>Thu và chi của một loại tiền. Không bao giờ cộng hai loại tiền với nhau.</summary>
public class CurrencyTotalsDto
{
    public string Currency { get; set; } = string.Empty;
    public decimal Income { get; set; }
    public decimal Expense { get; set; }
}
