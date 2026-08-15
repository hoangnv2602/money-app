using DDD.Application.Contracts.Abstractions.Infrastructure;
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

    public async Task SendAsync(string to, string subject, string htmlBody, CancellationToken cancellationToken = default)
    {
        var message = new MimeMessage();
        message.From.Add(new MailboxAddress(_options.FromName, _options.FromAddress));
        message.To.Add(MailboxAddress.Parse(to));
        message.Subject = subject;
        message.Body = new BodyBuilder { HtmlBody = htmlBody }.ToMessageBody();

        using var client = new SmtpClient();

        try
        {
            var secureOption = _options.UseSsl
                ? SecureSocketOptions.StartTlsWhenAvailable
                : SecureSocketOptions.None;

            await client.ConnectAsync(_options.SmtpHost, _options.SmtpPort, secureOption, cancellationToken);

            if (!string.IsNullOrWhiteSpace(_options.Username))
            {
                await client.AuthenticateAsync(_options.Username, _options.Password, cancellationToken);
            }

            await client.SendAsync(message, cancellationToken);
            await client.DisconnectAsync(true, cancellationToken);

            _logger.LogInformation("Email sent to {Recipient} with subject {Subject}", to, subject);
        }
        catch (Exception ex)
        {
            // Không ném ra ngoài: luồng nghiệp vụ (quên mật khẩu, đăng ký...) không nên
            // fail chỉ vì SMTP chết. Lỗi được ghi log để còn truy được.
            _logger.LogError(ex, "Failed to send email to {Recipient} via {Host}:{Port}",
                to, _options.SmtpHost, _options.SmtpPort);
        }
    }

    public Task SendVerificationEmailAsync(string to, string verificationLink, CancellationToken cancellationToken = default)
    {
        var body = BuildActionEmail(
            heading: "Xác thực email",
            message: "Nhấn vào nút bên dưới để xác thực địa chỉ email của bạn.",
            actionLabel: "Xác thực email",
            actionUrl: verificationLink,
            footer: null);

        return SendAsync(to, "Xác thực email SupperApp", body, cancellationToken);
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
