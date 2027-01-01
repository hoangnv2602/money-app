using DDD.Abstractions.Infrastructure;
using DDD.Infrastructure.Emails;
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

    private async Task<bool> SendAsync(string to, EmailContent content, CancellationToken cancellationToken)
    {
        var message = new MimeMessage();
        message.From.Add(new MailboxAddress(_options.FromName, _options.FromAddress));
        message.To.Add(MailboxAddress.Parse(to));
        message.Subject = content.Subject;
        message.Body = new BodyBuilder { HtmlBody = content.Html, TextBody = content.Text }.ToMessageBody();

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
        string to, string code, int validMinutes, CancellationToken cancellationToken = default) =>
        SendAsync(to, EmailTemplates.VerificationCode(code, validMinutes), cancellationToken);

    public Task SendPasswordResetEmailAsync(
        string to, string resetLink, int validMinutes, CancellationToken cancellationToken = default) =>
        SendAsync(to, EmailTemplates.PasswordReset(resetLink, validMinutes), cancellationToken);

    public Task SendWalletInvitationEmailAsync(
        string to, string ownerName, string walletName, bool canWrite, CancellationToken cancellationToken = default) =>
        SendAsync(to, EmailTemplates.WalletInvitation(to, ownerName, walletName, canWrite), cancellationToken);

    public Task SendTransferReportedEmailAsync(
        string to, TransferReportedEmail order, CancellationToken cancellationToken = default) =>
        SendAsync(to, EmailTemplates.TransferReported(order), cancellationToken);

    public Task SendPlanActivatedEmailAsync(
        string to, PlanActivatedEmail order, CancellationToken cancellationToken = default) =>
        SendAsync(to, EmailTemplates.PlanActivated(order), cancellationToken);
}
