using System.Net.Mail;

namespace DDD.Abstractions.Infrastructure;

/// <summary>
/// Kiểm tra cấu hình gửi thư trên máy chủ thật. Gửi thư hỏng thì chỉ có một dòng log, nên
/// thiếu cấu hình mà vẫn khởi động được là không ai biết cho tới khi người dùng kêu.
/// </summary>
public static class MailSettingsValidator
{
    /// <returns>Danh sách lỗi; rỗng là dùng được.</returns>
    public static IReadOnlyList<string> Validate(
        EmailOptions email, string? resetPasswordUrl, string? customerResetPasswordUrl = null)
    {
        var errors = new List<string>();

        if (string.IsNullOrWhiteSpace(email.SmtpHost))
            errors.Add("Email__SmtpHost: chưa đặt máy chủ SMTP.");

        if (email.SmtpPort is < 1 or > 65535)
            errors.Add("Email__SmtpPort: cổng không hợp lệ.");

        if (!MailAddress.TryCreate(email.FromAddress, out var from)
            || from.Host.EndsWith(".local", StringComparison.OrdinalIgnoreCase))
            errors.Add("Email__FromAddress: phải là địa chỉ thật, thuộc tên miền đã xác thực với nhà cung cấp mail.");

        if (string.IsNullOrWhiteSpace(email.Username) != string.IsNullOrWhiteSpace(email.Password))
            errors.Add("Email__Username và Email__Password: phải đặt cả hai hoặc bỏ trống cả hai.");

        if (!string.IsNullOrWhiteSpace(email.Password) && !email.UseSsl)
            errors.Add("Email__UseSsl: phải bật khi có mật khẩu, nếu không mật khẩu đi qua mạng không mã hoá.");

        if (!IsPublicHttps(resetPasswordUrl))
            errors.Add("JWT__ResetPasswordUrl: phải là địa chỉ https của trang đặt lại mật khẩu.");

        if (!string.IsNullOrWhiteSpace(customerResetPasswordUrl) && !IsPublicHttps(customerResetPasswordUrl))
            errors.Add("JWT__CustomerResetPasswordUrl: phải là địa chỉ https, hoặc bỏ trống.");

        return errors;
    }

    private static bool IsPublicHttps(string? value) =>
        Uri.TryCreate(value, UriKind.Absolute, out var url) && url.Scheme == Uri.UriSchemeHttps && !url.IsLoopback;
}
