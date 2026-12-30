using System.Net;
using DDD.Abstractions.Infrastructure;
using MailKit.Net.Smtp;
using MailKit.Security;
using Microsoft.Extensions.Logging;
using MimeKit;

namespace DDD.Infrastructure.Services;

/// <summary>
/// Gửi mail qua SMTP bằng MailKit. Ở Development trỏ vào Mailpit
/// (không TLS, không đăng nhập) — mail không đi ra ngoài internet.
/// </summary>
public class EmailService : IEmailService
{
    private readonly EmailOptions _options;
    private readonly ILogger<EmailService> _logger;

    public EmailService(EmailOptions options, ILogger<EmailService> logger)
    {
        _options = options;
        _logger = logger;
    }

    public async Task<bool> SendAsync(string to, string subject, string htmlBody, CancellationToken cancellationToken = default)
    {
        var message = new MimeMessage();
        message.From.Add(new MailboxAddress(_options.FromName, _options.FromAddress));
        message.To.Add(MailboxAddress.Parse(to));
        message.Subject = subject;
        message.Body = new BodyBuilder { HtmlBody = htmlBody }.ToMessageBody();

        using var client = new SmtpClient();

        try
        {
            // Bắt buộc mã hoá khi đã bật: "có thì dùng" là để kẻ đứng giữa ép về không mã hoá
            // rồi đọc được mật khẩu SMTP. Cổng 465 mã hoá từ đầu nên không có bước STARTTLS.
            var secureOption = !_options.UseSsl ? SecureSocketOptions.None
                : _options.SmtpPort == 465 ? SecureSocketOptions.SslOnConnect
                : SecureSocketOptions.StartTls;

            await client.ConnectAsync(_options.SmtpHost, _options.SmtpPort, secureOption, cancellationToken);

            if (!string.IsNullOrWhiteSpace(_options.Username))
            {
                await client.AuthenticateAsync(_options.Username, _options.Password, cancellationToken);
            }

            await client.SendAsync(message, cancellationToken);
            await client.DisconnectAsync(true, cancellationToken);

            // Không ghi tiêu đề: tiêu đề thư xác minh có chứa mã.
            _logger.LogInformation("Email sent to {Recipient}", to);
            return true;
        }
        catch (Exception ex)
        {
            // Không ném ra ngoài: luồng nghiệp vụ (quên mật khẩu, đăng ký...) không nên
            // fail chỉ vì SMTP chết. Lỗi được ghi log để còn truy được.
            _logger.LogError(ex, "Failed to send email to {Recipient} via {Host}:{Port}",
                to, _options.SmtpHost, _options.SmtpPort);
            return false;
        }
    }

    public Task<bool> SendVerificationCodeEmailAsync(
        string to, string code, int validMinutes, CancellationToken cancellationToken = default)
    {
        var body = $"""
            <html>
              <body style="font-family:sans-serif;line-height:1.6;color:#111827">
                <h2>Xác minh email</h2>
                <p>Nhập mã này vào app SupperApp để xác minh email của bạn:</p>
                <p style="font-size:32px;font-weight:bold;letter-spacing:6px">{code}</p>
                <p style="color:#6b7280;font-size:13px">
                  Mã có hiệu lực trong {validMinutes} phút. Đừng đưa mã cho bất kỳ ai.
                  Nếu bạn không đăng ký SupperApp, hãy bỏ qua email này.
                </p>
              </body>
            </html>
            """;

        return SendAsync(to, $"{code} là mã xác minh SupperApp", body, cancellationToken);
    }

    public Task SendPasswordResetEmailAsync(string to, string resetLink, CancellationToken cancellationToken = default)
    {
        var body = BuildActionEmail(
            heading: "Đặt lại mật khẩu",
            message: "Bạn vừa yêu cầu đặt lại mật khẩu. Nhấn vào nút bên dưới để tạo mật khẩu mới.",
            actionLabel: "Đặt lại mật khẩu",
            actionUrl: resetLink,
            footer: "Liên kết chỉ dùng được một lần và sẽ hết hạn sau 1 giờ. " +
                    "Nếu bạn không yêu cầu, hãy bỏ qua email này.");

        return SendAsync(to, "Đặt lại mật khẩu SupperApp", body, cancellationToken);
    }

    public Task SendWalletInvitationEmailAsync(
        string to, string ownerName, string walletName, bool canWrite, CancellationToken cancellationToken = default)
    {
        // Tên người và tên ví do người dùng tự gõ, và thư này đi tới người lạ: không mã hoá
        // thì ai cũng chèn được liên kết giả vào một lá thư mang tên SupperApp.
        var owner = WebUtility.HtmlEncode(ownerName);
        var wallet = WebUtility.HtmlEncode(walletName);
        var email = WebUtility.HtmlEncode(to);
        var permission = canWrite
            ? "Bạn sẽ xem được ví và ghi giao dịch vào ví."
            : "Bạn sẽ xem được số dư và giao dịch của ví.";

        var body = $"""
            <html>
              <body style="font-family:sans-serif;line-height:1.6;color:#111827">
                <h2>Lời mời dùng chung ví</h2>
                <p><b>{owner}</b> mời bạn dùng chung ví <b>{wallet}</b> trên SupperApp. {permission}</p>
                <p>Mở app SupperApp, đăng nhập (hoặc đăng ký) bằng đúng email <b>{email}</b>,
                   vào Tài khoản → Lời mời chia sẻ ví, rồi bấm Đồng ý.</p>
                <p style="color:#6b7280;font-size:13px">
                  Nếu bạn không quen người này, hãy bỏ qua email. Chưa bấm Đồng ý thì không có gì xảy ra.
                </p>
              </body>
            </html>
            """;

        return SendAsync(to, "Lời mời dùng chung ví trên SupperApp", body, cancellationToken);
    }

    public Task SendInvoiceEmailAsync(string to, string invoiceDetails, CancellationToken cancellationToken = default)
    {
        var body = $"""
            <html><body style="font-family:sans-serif">
              <h2>Hoá đơn</h2>
              <pre>{invoiceDetails}</pre>
            </body></html>
            """;

        return SendAsync(to, "Hoá đơn SupperApp", body, cancellationToken);
    }

    private static string BuildActionEmail(
        string heading, string message, string actionLabel, string actionUrl, string? footer)
    {
        var footerHtml = footer is null
            ? string.Empty
            : $"""<p style="color:#6b7280;font-size:13px">{footer}</p>""";

        return $"""
            <html>
              <body style="font-family:sans-serif;line-height:1.6;color:#111827">
                <h2>{heading}</h2>
                <p>{message}</p>
                <p>
                  <a href="{actionUrl}"
                     style="display:inline-block;padding:10px 18px;background:#2563eb;color:#fff;
                            border-radius:6px;text-decoration:none">{actionLabel}</a>
                </p>
                <p style="color:#6b7280;font-size:13px">
                  Nếu nút không bấm được, mở liên kết này:<br />
                  <a href="{actionUrl}">{actionUrl}</a>
                </p>
                {footerHtml}
              </body>
            </html>
            """;
    }
}
