using DDD.Domain.Entities;

namespace DDD.Domain.Interfaces.Repositories;

public interface IPasswordResetTokenRepository
{
    Task<PasswordResetToken?> GetByTokenHashAsync(string tokenHash);
    Task<PasswordResetToken> AddAsync(PasswordResetToken token);
    Task UpdateAsync(PasswordResetToken token);

    /// <summary>Thu hồi mọi vé chưa dùng của email này (mỗi lần yêu cầu mới huỷ vé cũ).</summary>
    Task InvalidateActiveTokensAsync(string email, AccountType userType, DateTime usedAt);
}
