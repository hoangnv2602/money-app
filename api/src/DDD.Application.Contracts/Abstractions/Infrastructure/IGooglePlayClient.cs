namespace DDD.Abstractions.Infrastructure;

/// <summary>Hỏi Google về một gói đã mua. App gửi gì lên cũng phải hỏi lại ở đây rồi mới tin.</summary>
public interface IGooglePlayClient
{
    /// <summary>Null khi Google không nhận ra mã mua hàng, hoặc mã đã quá cũ.</summary>
    /// <exception cref="Exceptions.ServiceUnavailableException">Không hỏi được Google lúc này.</exception>
    Task<GooglePlayPurchase?> GetSubscriptionAsync(string purchaseToken, CancellationToken cancellationToken = default);

    /// <summary>Báo đã giao gói. Quá 3 ngày không báo thì Google tự hoàn tiền cho khách.</summary>
    Task AcknowledgeAsync(string productId, string purchaseToken, CancellationToken cancellationToken = default);
}
