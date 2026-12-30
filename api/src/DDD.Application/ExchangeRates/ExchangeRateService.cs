using DDD.Abstractions.Infrastructure;

namespace DDD.ExchangeRates;

public class ExchangeRateService : IExchangeRateService
{
    private readonly ICurrencyRateProvider _rateProvider;

    public ExchangeRateService(ICurrencyRateProvider rateProvider)
    {
        _rateProvider = rateProvider;
    }

    public async Task<ExchangeRateDto> GetRateAsync(string from, string to)
    {
        if (string.IsNullOrWhiteSpace(from) || string.IsNullOrWhiteSpace(to))
            throw new ArgumentException("Thiếu loại tiền cần quy đổi.");

        var fromCode = from.Trim().ToUpperInvariant();
        var toCode = to.Trim().ToUpperInvariant();

        var rate = await _rateProvider.GetRateAsync(fromCode, toCode);

        return new ExchangeRateDto
        {
            From = fromCode,
            To = toCode,
            Rate = rate,
            AsOf = DateTime.UtcNow
        };
    }
}
