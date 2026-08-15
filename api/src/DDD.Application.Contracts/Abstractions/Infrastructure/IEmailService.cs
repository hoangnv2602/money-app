namespace DDD.Application.Contracts.Abstractions.Infrastructure;

public interface IEmailService
{
    Task SendAsync(string to, string subject, string htmlBody, CancellationToken cancellationToken = default);
    Task SendVerificationEmailAsync(string to, string verificationLink, CancellationToken cancellationToken = default);
    Task SendPasswordResetEmailAsync(string to, string resetLink, CancellationToken cancellationToken = default);
    Task SendInvoiceEmailAsync(string to, string invoiceDetails, CancellationToken cancellationToken = default);
}