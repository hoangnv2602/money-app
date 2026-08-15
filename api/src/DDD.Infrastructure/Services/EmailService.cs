using DDD.Application.Contracts.Abstractions.Infrastructure;

namespace DDD.Infrastructure.Services;

public class EmailService : IEmailService
{
    private readonly string _smtpHost;
    private readonly int _smtpPort;
    private readonly string _smtpUsername;
    private readonly string _smtpPassword;
    private readonly bool _useSsl;

    public EmailService(string smtpHost, int smtpPort, string smtpUsername, string smtpPassword, bool useSsl = true)
    {
        _smtpHost = smtpHost;
        _smtpPort = smtpPort;
        _smtpUsername = smtpUsername;
        _smtpPassword = smtpPassword;
        _useSsl = useSsl;
    }

    public async Task SendAsync(string to, string subject, string htmlBody, CancellationToken cancellationToken = default)
    {
        // In production, implement actual email sending using SmtpClient or MailKit
        Console.WriteLine($"[Email] To: {to}, Subject: {subject}");
        await Task.CompletedTask;
    }

    public async Task SendVerificationEmailAsync(string to, string verificationLink, CancellationToken cancellationToken = default)
    {
        var body = $@"
            <html>
            <body>
                <h2>Email Verification</h2>
                <p>Please click the link below to verify your email:</p>
                <a href='{verificationLink}'>Verify Email</a>
            </body>
            </html>
        ";
        await SendAsync(to, "Verify Your Email", body, cancellationToken);
    }

    public async Task SendPasswordResetEmailAsync(string to, string resetLink, CancellationToken cancellationToken = default)
    {
        var body = $@"
            <html>
            <body>
                <h2>Password Reset</h2>
                <p>Please click the link below to reset your password:</p>
                <a href='{resetLink}'>Reset Password</a>
                <p>This link will expire in 24 hours.</p>
            </body>
            </html>
        ";
        await SendAsync(to, "Reset Your Password", body, cancellationToken);
    }

    public async Task SendInvoiceEmailAsync(string to, string invoiceDetails, CancellationToken cancellationToken = default)
    {
        var body = $@"
            <html>
            <body>
                <h2>Invoice</h2>
                <p>Your invoice details:</p>
                <pre>{invoiceDetails}</pre>
            </body>
            </html>
        ";
        await SendAsync(to, "Your Invoice", body, cancellationToken);
    }
}