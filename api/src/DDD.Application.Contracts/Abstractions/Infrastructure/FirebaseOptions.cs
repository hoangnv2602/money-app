namespace DDD.Abstractions.Infrastructure;

/// <summary>Cấu hình Firebase Admin SDK, bind từ section "Firebase".</summary>
public class FirebaseOptions
{
    public const string SectionName = "Firebase";

    /// <summary>
    /// Nội dung JSON của service-account key tải từ Firebase Console. Đây là bí mật thật
    /// (không phải giá trị giả cho Development như JWT:Secret) nên KHÔNG đặt trong
    /// appsettings.Development.json — nạp qua user-secrets hoặc biến môi trường
    /// Firebase__ServiceAccountJson.
    /// </summary>
    public string ServiceAccountJson { get; set; } = string.Empty;
}
