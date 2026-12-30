namespace DDD.Abstractions.Infrastructure;

public interface IEmailService
{
    /// <returns>False khi máy chủ thư từ chối hoặc không kết nối được; lỗi đã được ghi log.</returns>
    Task<bool> SendVerificationCodeEmailAsync(string to, string code, int validMinutes, CancellationToken cancellationToken = default);
    Task SendPasswordResetEmailAsync(string to, string resetLink, int validMinutes, CancellationToken cancellationToken = default);
    Task SendWalletInvitationEmailAsync(string to, string ownerName, string walletName, bool canWrite, CancellationToken cancellationToken = default);
    Task SendInvoiceEmailAsync(string to, string invoiceDetails, CancellationToken cancellationToken = default);
}
