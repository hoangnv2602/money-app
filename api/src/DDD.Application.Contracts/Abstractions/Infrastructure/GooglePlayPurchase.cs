namespace DDD.Abstractions.Infrastructure;

/// <summary>Phần cần dùng trong <c>SubscriptionPurchaseV2</c> của Google Play.</summary>
public record GooglePlayPurchase
{
    public required string State { get; init; }
    public required string ProductId { get; init; }
    public DateTime? ExpiresAt { get; init; }

    /// <summary>Mỗi lần gia hạn Google cấp một mã đơn mới.</summary>
    public string? OrderId { get; init; }
    public bool NeedsAcknowledgement { get; init; }

    /// <summary>Mã mua hàng cũ mà lần mua này thay thế (đổi gói, đăng ký lại).</summary>
    public string? LinkedPurchaseToken { get; init; }

    /// <summary>Id khách hàng mà app gắn vào lúc mua.</summary>
    public string? AccountId { get; init; }

    /// <summary>Mua bằng tài khoản thử, không có tiền thật.</summary>
    public bool IsTest { get; init; }
}
