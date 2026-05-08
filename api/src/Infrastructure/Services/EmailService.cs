using System.Net;
using System.Net.Mail;

namespace Api.Src.Infrastructure.Services;

public interface IEmailService
{
    Task SendEmailAsync(string to, string subject, string htmlBody);
    Task SendVerificationEmailAsync(string to, string fullName, string verificationLink);
    Task SendPasswordResetEmailAsync(string to, string fullName, string resetLink);
}

public class EmailService : IEmailService
{
    private readonly EmailSettings _settings;
    private readonly ILogger<EmailService> _logger;

    public EmailService(EmailSettings settings, ILogger<EmailService> logger)
    {
        _settings = settings;
        _logger = logger;
    }

    public async Task SendEmailAsync(string to, string subject, string htmlBody)
    {
        if (!_settings.Enabled)
        {
            _logger.LogInformation("Email sending is disabled. Would send email to {To} with subject: {Subject}", to, subject);
            return;
        }

        try
        {
            using var client = new SmtpClient(_settings.SmtpHost, _settings.SmtpPort)
            {
                EnableSsl = _settings.UseSsl,
                Credentials = new NetworkCredential(_settings.Username, _settings.Password)
            };

            var message = new MailMessage
            {
                From = new MailAddress(_settings.FromEmail, _settings.FromName),
                Subject = subject,
                Body = htmlBody,
                IsBodyHtml = true
            };
            message.To.Add(to);

            await client.SendMailAsync(message);
            _logger.LogInformation("Email sent successfully to {To}", to);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to send email to {To}", to);
            // Don't throw - email failure shouldn't break the flow
        }
    }

    public async Task SendVerificationEmailAsync(string to, string fullName, string verificationLink)
    {
        var htmlBody = $@"
<!DOCTYPE html>
<html>
<head>
    <meta charset='utf-8'>
</head>
<body style='font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 20px;'>
    <div style='background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); padding: 30px; text-align: center; border-radius: 10px 10px 0 0;'>
        <h1 style='color: white; margin: 0;'>Supper App</h1>
    </div>
    <div style='background: white; padding: 30px; border: 1px solid #e0e0e0; border-top: none;'>
        <h2 style='color: #333; margin-top: 0;'>Xác thực email</h2>
        <p>Xin chào <strong>{fullName}</strong>,</p>
        <p>Cảm ơn bạn đã đăng ký tài khoản Supper App. Vui lòng click vào nút bên dưới để xác thực email của bạn:</p>
        <div style='text-align: center; margin: 30px 0;'>
            <a href='{verificationLink}' style='background-color: #667eea; color: white; padding: 12px 30px; text-decoration: none; border-radius: 5px; font-weight: bold;'>Xác thực email</a>
        </div>
        <p style='color: #666; font-size: 14px;'>Hoặc copy link này vào trình duyệt:</p>
        <p style='color: #667eea; font-size: 12px; word-break: break-all;'>{verificationLink}</p>
        <p style='color: #999; font-size: 12px;'>Link này sẽ hết hạn sau 24 giờ.</p>
    </div>
    <div style='background: #f5f5f5; padding: 20px; text-align: center; border-radius: 0 0 10px 10px; border: 1px solid #e0e0e0; border-top: none;'>
        <p style='color: #999; font-size: 12px; margin: 0;'>© 2024 Supper App. All rights reserved.</p>
    </div>
</body>
</html>";

        await SendEmailAsync(to, "Xác thực email - Supper App", htmlBody);
    }

    public async Task SendPasswordResetEmailAsync(string to, string fullName, string resetLink)
    {
        var htmlBody = $@"
<!DOCTYPE html>
<html>
<head>
    <meta charset='utf-8'>
</head>
<body style='font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 20px;'>
    <div style='background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%); padding: 30px; text-align: center; border-radius: 10px 10px 0 0;'>
        <h1 style='color: white; margin: 0;'>Supper App</h1>
    </div>
    <div style='background: white; padding: 30px; border: 1px solid #e0e0e0; border-top: none;'>
        <h2 style='color: #333; margin-top: 0;'>Quên mật khẩu</h2>
        <p>Xin chào <strong>{fullName}</strong>,</p>
        <p>Chúng tôi đã nhận được yêu cầu đặt lại mật khẩu cho tài khoản của bạn. Click vào nút bên dưới để đặt lại mật khẩu:</p>
        <div style='text-align: center; margin: 30px 0;'>
            <a href='{resetLink}' style='background-color: #f5576c; color: white; padding: 12px 30px; text-decoration: none; border-radius: 5px; font-weight: bold;'>Đặt lại mật khẩu</a>
        </div>
        <p style='color: #666; font-size: 14px;'>Hoặc copy link này vào trình duyệt:</p>
        <p style='color: #f5576c; font-size: 12px; word-break: break-all;'>{resetLink}</p>
        <p style='color: #999; font-size: 12px;'>Link này sẽ hết hạn sau 1 giờ.</p>
        <p style='color: #999; font-size: 12px;'>Nếu bạn không yêu cầu đặt lại mật khẩu, vui lòng bỏ qua email này.</p>
    </div>
    <div style='background: #f5f5f5; padding: 20px; text-align: center; border-radius: 0 0 10px 10px; border: 1px solid #e0e0e0; border-top: none;'>
        <p style='color: #999; font-size: 12px; margin: 0;'>© 2024 Supper App. All rights reserved.</p>
    </div>
</body>
</html>";

        await SendEmailAsync(to, "Đặt lại mật khẩu - Supper App", htmlBody);
    }
}

public class EmailSettings
{
    public bool Enabled { get; set; } = false;
    public string SmtpHost { get; set; } = string.Empty;
    public int SmtpPort { get; set; } = 587;
    public bool UseSsl { get; set; } = true;
    public string Username { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;
    public string FromEmail { get; set; } = string.Empty;
    public string FromName { get; set; } = "Supper App";
}
