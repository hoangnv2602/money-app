using DDD.Abstractions.Infrastructure;
using DDD.ExchangeRates;
using NSubstitute;

namespace DDD.Application.Tests.ExchangeRates;

public class ExchangeRateServiceTests
{
    private readonly ICurrencyRateProvider _rateProvider = Substitute.For<ICurrencyRateProvider>();

    private ExchangeRateService CreateService() => new(_rateProvider);

    [Fact]
    public async Task GetRate_normalizes_currency_codes_to_upper_case()
    {
        _rateProvider.GetRateAsync("USD", "VND").Returns(26000m);

        var result = await CreateService().GetRateAsync("usd", "vnd");

        Assert.Equal("USD", result.From);
        Assert.Equal("VND", result.To);
        Assert.Equal(26000m, result.Rate);
        await _rateProvider.Received(1).GetRateAsync("USD", "VND");
    }

    [Fact]
    public async Task GetRate_rejects_a_missing_currency()
    {
        await Assert.ThrowsAsync<ArgumentException>(
            () => CreateService().GetRateAsync("", "VND"));

        await _rateProvider.DidNotReceive().GetRateAsync(Arg.Any<string>(), Arg.Any<string>());
    }

    [Fact]
    public async Task GetRate_lets_the_provider_failure_bubble_up()
    {
        _rateProvider.GetRateAsync("USD", "XXX")
            .Returns<decimal>(_ => throw new InvalidOperationException("Không lấy được tỉ giá lúc này, vui lòng thử lại."));

        await Assert.ThrowsAsync<InvalidOperationException>(
            () => CreateService().GetRateAsync("USD", "XXX"));
    }
}
