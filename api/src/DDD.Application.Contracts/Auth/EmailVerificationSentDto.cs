namespace DDD.Auth;

public class EmailVerificationSentDto
{
    public string Email { get; set; } = string.Empty;

    /// <summary>Đã xác minh từ trước nên không gửi thư nào.</summary>
    public bool AlreadyVerified { get; set; }

    /// <summary>Bao nhiêu giây nữa thì xin được mã khác.</summary>
    public int ResendAfterSeconds { get; set; }
}
