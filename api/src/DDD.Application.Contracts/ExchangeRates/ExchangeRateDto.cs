namespace DDD.ExchangeRates;

public class ExchangeRateDto
{
    public string From { get; set; } = string.Empty;
    public string To { get; set; } = string.Empty;
    public decimal Rate { get; set; }
    public DateTime AsOf { get; set; }
}
