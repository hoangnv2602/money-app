using System.Globalization;
using DDD.Abstractions.Infrastructure;
using DDD.Subscriptions;

namespace DDD.Infrastructure.Services;

/// <summary>
/// Google Play giả. Mã mua hàng tự mang đủ thông tin, dạng <c>thu|mã gói|id khách|hết hạn|dùng được từ</c> (giây Unix),
/// đổi gói thì nối thêm nguyên mã cũ ở cuối, nên server không phải nhớ gì. Bản ghép đôi bên app là <c>trial_store.dart</c>.
/// </summary>
public class FakeGooglePlayClient : IGooglePlayClient
{
    public Task<GooglePlayPurchase?> GetSubscriptionAsync(
        string purchaseToken, CancellationToken cancellationToken = default) => Task.FromResult(Parse(purchaseToken));

    public Task AcknowledgeAsync(
        string productId, string purchaseToken, CancellationToken cancellationToken = default) => Task.CompletedTask;

    private static GooglePlayPurchase? Parse(string token)
    {
        var parts = token.Split('|', 6);
        if (parts is not ["thu", var product, var account, var expiry, var ready, .. var replaced]) return null;
        if (Time(expiry) is not { } expiresAt || Time(ready) is not { } readyAt) return null;

        var now = DateTime.UtcNow;
        return new GooglePlayPurchase
        {
            State = now < readyAt ? GooglePlayStates.Pending
                : now < expiresAt ? GooglePlayStates.Active
                : GooglePlayStates.Expired,
            ProductId = product,
            AccountId = account,
            ExpiresAt = expiresAt,
            OrderId = $"THU-{ready}",
            LinkedPurchaseToken = replaced.FirstOrDefault(),
            IsTest = true
        };
    }

    private static DateTime? Time(string seconds) =>
        long.TryParse(seconds, NumberStyles.None, CultureInfo.InvariantCulture, out var value) && value < 10_000_000_000
            ? DateTimeOffset.FromUnixTimeSeconds(value).UtcDateTime
            : null;
}
