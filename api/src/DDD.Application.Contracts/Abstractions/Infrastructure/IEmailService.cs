namespace DDD.Abstractions.Infrastructure;

public interface IEmailService
{
    /// <returns>False khi máy chủ thư từ chối hoặc không kết nối được; lỗi đã được ghi log.</returns>
    Task<bool> SendVerificationCodeEmailAsync(string to, string code, int validMinutes, CancellationToken cancellationToken = default);
    Task SendPasswordResetEmailAsync(string to, string resetLink, int validMinutes, CancellationToken cancellationToken = default);
    Task SendWalletInvitationEmailAsync(string to, string ownerName, string walletName, bool canWrite, CancellationToken cancellationToken = default);

    /// <summary>Báo quản trị có khách nói đã chuyển tiền, cần đối chiếu sao kê.</summary>
    Task SendTransferReportedEmailAsync(string to, TransferReportedEmail order, CancellationToken cancellationToken = default);

    /// <summary>Báo khách là gói đã mở sau khi quản trị xác nhận tiền về.</summary>
    Task SendPlanActivatedEmailAsync(string to, PlanActivatedEmail order, CancellationToken cancellationToken = default);
}
