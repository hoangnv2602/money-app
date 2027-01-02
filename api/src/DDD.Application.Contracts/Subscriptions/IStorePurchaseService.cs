namespace DDD.Subscriptions;

/// <summary>Gói mua trong app qua cửa hàng ứng dụng.</summary>
public interface IStorePurchaseService
{
    /// <summary>
    /// Mở gói theo một lần mua trên Google Play; gọi lại với cùng mã là làm mới. Null khi lần mua chưa cho
    /// dùng gói (chờ thanh toán, đã hết hạn).
    /// </summary>
    /// <exception cref="ArgumentException">Google không nhận ra mã mua hàng.</exception>
    /// <exception cref="InvalidOperationException">Lần mua này thuộc về tài khoản khác.</exception>
    /// <exception cref="Exceptions.ServiceUnavailableException">Chưa cấu hình, hoặc không hỏi được Google.</exception>
    Task<SubscriptionDto?> RegisterGooglePlayAsync(Guid customerId, GooglePlayPurchaseRequest request);

    /// <summary>Hỏi lại Google về các gói tới hạn kiểm: gia hạn, huỷ, hoàn tiền. Chỉ cho việc chạy nền.</summary>
    Task<int> RecheckDueInternalAsync(CancellationToken cancellationToken = default);
}
