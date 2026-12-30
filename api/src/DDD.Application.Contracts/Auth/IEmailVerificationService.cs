namespace DDD.Auth;

public interface IEmailVerificationService
{
    /// <summary>
    /// Gửi mã 6 số tới email của người đang đăng nhập. Vừa gửi xong mà gọi lại thì không gửi
    /// thêm thư, chỉ báo còn phải chờ bao lâu.
    /// </summary>
    /// <exception cref="ArgumentException">Đã xin quá nhiều mã trong ngày.</exception>
    /// <exception cref="InvalidOperationException">Máy chủ không gửi được thư.</exception>
    Task<EmailVerificationSentDto> SendCodeAsync();

    /// <exception cref="ArgumentException">Mã sai, hết hạn, hoặc đã nhập sai quá nhiều lần.</exception>
    Task ConfirmAsync(ConfirmEmailRequest request);
}
