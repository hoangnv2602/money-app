namespace DDD.Auth;

/// <summary>
/// Xác nhận lại danh tính trước khi xoá tài khoản: chỉ cần một trong hai. Có cả đường
/// Google vì tài khoản tạo bằng Google mang mật khẩu ngẫu nhiên không ai biết — bắt nhập
/// mật khẩu thì họ không bao giờ tự xoá được.
/// </summary>
public class DeleteAccountRequest
{
    public string? Password { get; set; }

    /// <summary>ID token Google của đúng email đang đăng nhập.</summary>
    public string? GoogleIdToken { get; set; }
}
