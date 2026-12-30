namespace DDD.Wallets;

public class CurrencyTotalDto
{
    public string Currency { get; set; } = string.Empty;
    public decimal Total { get; set; }
    public int WalletCount { get; set; }
}
