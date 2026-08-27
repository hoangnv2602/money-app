namespace DDD.Abstractions.Infrastructure;

/// <summary>Cấu hình xác thực Google Sign-In, bind từ section "Google".</summary>
public class GoogleAuthOptions
{
    public const string SectionName = "Google";

    /// <summary>
    /// OAuth Client ID lấy từ Google Cloud Console — dùng làm audience khi kiểm ID token
    /// client gửi lên. Rỗng thì <see cref="IGoogleAuthVerifier"/> từ chối mọi token thay
    /// vì âm thầm bỏ qua bước kiểm audience (chấp nhận token cấp cho ứng dụng bất kỳ).
    /// </summary>
    public string ClientId { get; set; } = string.Empty;
}
