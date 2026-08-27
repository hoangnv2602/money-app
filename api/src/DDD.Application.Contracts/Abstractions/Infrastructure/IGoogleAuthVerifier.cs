namespace DDD.Abstractions.Infrastructure;

/// <summary>Thông tin lấy được từ một ID token Google đã kiểm chữ ký hợp lệ.</summary>
public record GoogleAuthPayload(string Subject, string Email, bool EmailVerified, string? FullName);

/// <summary>
/// Kiểm chữ ký + audience của ID token do Google cấp cho client (app/web). Không tự gọi
/// API Google nào khác — chỉ xác nhận token thật sự do Google ký và cấp cho đúng app này.
/// </summary>
public interface IGoogleAuthVerifier
{
    /// <summary>Ném <see cref="InvalidOperationException"/> khi token giả mạo, hết hạn, hoặc sai audience.</summary>
    Task<GoogleAuthPayload> VerifyAsync(string idToken, CancellationToken cancellationToken = default);
}
