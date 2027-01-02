namespace DDD.Subscriptions;

public class GooglePlayPurchaseRequest
{
    /// <summary>Mã mua hàng Google Play trả cho app. Mua gói gì, tới bao giờ thì server tự hỏi Google.</summary>
    public string PurchaseToken { get; set; } = string.Empty;
}
