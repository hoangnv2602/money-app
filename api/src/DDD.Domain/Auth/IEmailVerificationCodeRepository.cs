namespace DDD.Auth;

public interface IEmailVerificationCodeRepository
{
    Task<EmailVerificationCode?> GetAsync(Guid customerId);

    /// <summary>Thêm mới, hoặc ghi đè mã cũ của tài khoản này.</summary>
    Task SaveAsync(EmailVerificationCode code);

    /// <summary>
    /// Trừ một lượt nhập trước khi so mã. Trả về false khi mã hết hạn hoặc hết lượt.
    /// Phải là một câu lệnh duy nhất: đọc rồi mới ghi thì gửi trăm yêu cầu cùng lúc là vượt
    /// được giới hạn.
    /// </summary>
    Task<bool> TryUseAttemptAsync(Guid customerId, int maxAttempts, DateTime now);

    Task DeleteAsync(Guid customerId);
}
