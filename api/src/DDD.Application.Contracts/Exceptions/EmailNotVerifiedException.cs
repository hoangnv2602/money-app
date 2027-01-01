using DDD.Localization;

namespace DDD.Exceptions;

/// <summary>
/// Thao tác dựa vào email mà email chưa xác minh. Middleware đổi thành 403 với mã
/// <c>EMAIL_NOT_VERIFIED</c> để app mở thẳng màn nhập mã.
/// </summary>
public class EmailNotVerifiedException : Exception
{
    public EmailNotVerifiedException()
        : base(Lang.Pick(
            "Hãy xác minh email của bạn trước khi dùng tính năng chia sẻ ví.",
            "Please verify your email before using wallet sharing."))
    {
    }
}
