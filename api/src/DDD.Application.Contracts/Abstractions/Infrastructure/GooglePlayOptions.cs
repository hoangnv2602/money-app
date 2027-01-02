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

    /// <summary>
    /// Nhận lần mua giả của app build kèm FAKE_STORE, để xem luồng mua khi chưa có Play Console. Ai cũng tự tạo được
    /// mã mua giả, nên ngoài Development mà bật thì server không khởi động.
    /// </summary>
    public bool FakeStore { get; set; }

    public bool IsConfigured => FakeStore || !string.IsNullOrWhiteSpace(ServiceAccountJson);
}
