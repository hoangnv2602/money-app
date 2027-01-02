namespace DDD.Subscriptions;

/// <summary>Giá trị <c>subscriptionState</c> của Google Play.</summary>
public static class GooglePlayStates
{
    public const string Pending = "SUBSCRIPTION_STATE_PENDING";
    public const string Active = "SUBSCRIPTION_STATE_ACTIVE";
    public const string Paused = "SUBSCRIPTION_STATE_PAUSED";
    /// <summary>Gia hạn hụt tiền nhưng Google còn cho dùng thêm vài ngày.</summary>
    public const string InGracePeriod = "SUBSCRIPTION_STATE_IN_GRACE_PERIOD";
    public const string OnHold = "SUBSCRIPTION_STATE_ON_HOLD";
    /// <summary>Đã tắt gia hạn, vẫn dùng được tới hết kỳ đã trả.</summary>
    public const string Canceled = "SUBSCRIPTION_STATE_CANCELED";
    public const string Expired = "SUBSCRIPTION_STATE_EXPIRED";

    public static bool AllowsUse(string state) => state is Active or InGracePeriod or Canceled;

    /// <summary>Chưa dùng được nhưng có thể mở lại, nên phải hỏi tiếp.</summary>
    public static bool MayRecover(string state) => state is Pending or Paused or OnHold;
}
