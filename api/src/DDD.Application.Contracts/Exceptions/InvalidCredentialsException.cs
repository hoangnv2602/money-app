using DDD.Localization;

namespace DDD.Exceptions;

/// <summary>
/// Sai email hoặc mật khẩu khi đăng nhập / làm mới phiên.
/// Ánh xạ sang HTTP 401 — đây là lỗi xác thực, không phải request hỏng (400), nên client
/// phân biệt được "nhập sai" với "gửi sai định dạng".
///
/// Thông điệp cố tình không nói rõ email có tồn tại hay không, để endpoint đăng nhập
/// không trở thành công cụ dò danh sách tài khoản đã đăng ký.
/// </summary>
public class InvalidCredentialsException : Exception
{
    public InvalidCredentialsException()
        : base(Lang.Pick("Email hoặc mật khẩu không đúng.", "Incorrect email or password."))
    {
    }

    public InvalidCredentialsException(string message) : base(message)
    {
    }
}
