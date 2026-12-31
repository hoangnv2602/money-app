namespace DDD.Payments;

/// <summary>Giá trị của <c>Subscription.PaymentMethod</c>; ràng buộc trong DB dùng đúng danh sách này.</summary>
public static class PaymentMethods
{
    public const string BankTransfer = "BankTransfer";
    public const string AppStore = "AppStore";
    public const string GooglePlay = "GooglePlay";

    /// <summary>Quản trị cấp tay, không qua thanh toán.</summary>
    public const string Manual = "Manual";
}
