namespace DDD.Auth;

public interface IEmailVerificationCodeRepository
{
    Task<EmailVerificationCode?> GetAsync(string email);

    /// <summary>Thêm mới, hoặc ghi đè mã cũ của email này. Tiện thể dọn những dòng đã quá cũ.</summary>
    Task SaveAsync(EmailVerificationCode code);

    /// <summary>
    /// Trừ một lượt nhập trước khi so mã. Trả về false khi mã hết hạn hoặc hết lượt.
    /// Phải là một câu lệnh duy nhất: đọc rồi mới ghi thì gửi trăm yêu cầu cùng lúc là vượt
    /// được giới hạn.
    /// </summary>
    Task<bool> TryUseAttemptAsync(string email, int maxAttempts, DateTime now);

    Task DeleteAsync(string email);
}
