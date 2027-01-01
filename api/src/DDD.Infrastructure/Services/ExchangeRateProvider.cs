using DDD.Localization;
using System.Text.Json;
using System.Text.Json.Serialization;
using DDD.Abstractions.Infrastructure;
using Microsoft.Extensions.Caching.Memory;
using Microsoft.Extensions.Logging;

namespace DDD.Infrastructure.Services;

/// <summary>
/// Gọi open.er-api.com — API tỉ giá công khai, miễn phí, không cần API key. Nguồn này
/// chỉ cập nhật khoảng một lần mỗi ngày, nên cache vài giờ là đủ và tránh gọi lại liên
/// tục cho cùng một loại tiền gốc.
/// </summary>
public class ExchangeRateProvider : ICurrencyRateProvider
{
    private static readonly TimeSpan CacheTtl = TimeSpan.FromHours(6);
    private static readonly JsonSerializerOptions JsonOptions = new()
    {
        PropertyNameCaseInsensitive = true
    };

    private readonly HttpClient _httpClient;
    private readonly IMemoryCache _cache;
    private readonly ILogger<ExchangeRateProvider> _logger;

    public ExchangeRateProvider(HttpClient httpClient, IMemoryCache cache, ILogger<ExchangeRateProvider> logger)
    {
        _httpClient = httpClient;
        _cache = cache;
        _logger = logger;
    }

    public async Task<decimal> GetRateAsync(string from, string to, CancellationToken cancellationToken = default)
    {
        var fromCode = from.Trim().ToUpperInvariant();
        var toCode = to.Trim().ToUpperInvariant();

        // Cùng loại tiền thì tỉ giá luôn là 1 — không cần hỏi bên ngoài.
        if (fromCode == toCode) return 1m;

        var rates = await GetRatesForBaseAsync(fromCode, cancellationToken);

        if (!rates.TryGetValue(toCode, out var rate))
            throw new InvalidOperationException(Lang.Pick(
                $"Không tìm thấy tỉ giá cho {toCode}.",
                $"No exchange rate found for {toCode}."));

        return rate;
    }

    private async Task<Dictionary<string, decimal>> GetRatesForBaseAsync(
        string baseCode, CancellationToken cancellationToken)
    {
        var cacheKey = $"exchange-rates:{baseCode}";

        if (_cache.TryGetValue(cacheKey, out Dictionary<string, decimal>? cached) && cached != null)
            return cached;

        try
        {
            using var response = await _httpClient.GetAsync($"v6/latest/{baseCode}", cancellationToken);
            response.EnsureSuccessStatusCode();

            using var stream = await response.Content.ReadAsStreamAsync(cancellationToken);
            var payload = await JsonSerializer.DeserializeAsync<OpenErApiResponse>(
                stream, JsonOptions, cancellationToken);

            if (payload is not { Result: "success", Rates: not null })
                throw new InvalidOperationException(Lang.Pick(
                    "Không lấy được tỉ giá lúc này, vui lòng thử lại.",
                    "Couldn't get exchange rates right now. Please try again."));

            _cache.Set(cacheKey, payload.Rates, CacheTtl);
            return payload.Rates;
        }
        catch (HttpRequestException ex)
        {
            _logger.LogError(ex, "Gọi API tỉ giá thất bại cho loại tiền gốc {BaseCode}", baseCode);
            throw new InvalidOperationException(Lang.Pick(
                "Không lấy được tỉ giá lúc này, vui lòng thử lại.",
                "Couldn't get exchange rates right now. Please try again."), ex);
        }
        catch (JsonException ex)
        {
            _logger.LogError(ex, "Phân tích JSON tỉ giá thất bại cho loại tiền gốc {BaseCode}", baseCode);
            throw new InvalidOperationException(Lang.Pick(
                "Không lấy được tỉ giá lúc này, vui lòng thử lại.",
                "Couldn't get exchange rates right now. Please try again."), ex);
        }
    }

    private class OpenErApiResponse
    {
        public string? Result { get; set; }
        [JsonPropertyName("rates")]
        public Dictionary<string, decimal>? Rates { get; set; }
    }
}
