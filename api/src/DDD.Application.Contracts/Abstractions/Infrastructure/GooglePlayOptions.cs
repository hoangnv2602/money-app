namespace DDD.Abstractions.Infrastructure;

/// <summary>Cấu hình kiểm tra hoá đơn Google Play, bind từ section "GooglePlay".</summary>
public class GooglePlayOptions
{
    public const string SectionName = "GooglePlay";

    public string PackageName { get; set; } = "com.supperapp.money_app";

    /// <summary>
    /// JSON của service account được cấp quyền xem đơn hàng trong Play Console. Là bí mật thật: nạp qua
    /// user-secrets hoặc biến môi trường GooglePlay__ServiceAccountJson. Để trống là chưa bán trong app.
    /// </summary>
    public string ServiceAccountJson { get; set; } = string.Empty;

    public bool IsConfigured => !string.IsNullOrWhiteSpace(ServiceAccountJson);
}
