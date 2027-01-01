namespace DDD.Exceptions;

/// <summary>Middleware đổi thành 403 với mã <c>AI_CONSENT_REQUIRED</c>.</summary>
public class AiConsentRequiredException : Exception
{
    public AiConsentRequiredException()
        : base("Bạn cần đồng ý gửi dữ liệu cho dịch vụ AI trước khi dùng chức năng này.")
    {
    }
}
