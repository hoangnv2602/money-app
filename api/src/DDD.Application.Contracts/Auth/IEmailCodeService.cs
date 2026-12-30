namespace DDD.Auth;

/// <summary>Mã 6 số chứng minh một người đọc được hộp thư của địa chỉ email.</summary>
public interface IEmailCodeService
{
    /// <summary>
    /// Vừa gửi xong mà gọi lại thì không gửi thêm thư, chỉ báo còn phải chờ bao lâu.
    /// </summary>
    /// <exception cref="ArgumentException">Email này đã nhận quá nhiều mã trong ngày.</exception>
    /// <exception cref="InvalidOperationException">Máy chủ không gửi được thư.</exception>
    Task<EmailVerificationSentDto> SendAsync(string email);

    /// <summary>Mã đúng vẫn còn dùng được cho tới khi gọi <see cref="ForgetAsync"/>.</summary>
    /// <exception cref="ArgumentException">Mã sai, hết hạn, hoặc đã nhập sai quá nhiều lần.</exception>
    Task EnsureCorrectAsync(string email, string? code);

    Task ForgetAsync(string email);
}
