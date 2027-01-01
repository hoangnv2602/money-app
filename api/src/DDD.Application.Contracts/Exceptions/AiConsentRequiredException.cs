using DDD.Localization;

namespace DDD.Exceptions;

/// <summary>Middleware đổi thành 403 với mã <c>AI_CONSENT_REQUIRED</c>.</summary>
public class AiConsentRequiredException : Exception
{
    public AiConsentRequiredException()
        : base(Lang.Pick(
            "Bạn cần đồng ý gửi dữ liệu cho dịch vụ AI trước khi dùng chức năng này.",
            "Please agree to send data to the AI service before using this feature."))
    {
    }
}
