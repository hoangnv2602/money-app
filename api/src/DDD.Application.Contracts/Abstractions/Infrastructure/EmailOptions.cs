namespace DDD.Application.Contracts.Abstractions.Infrastructure;

/// <summary>Cấu hình SMTP, bind từ section "Email".</summary>
public class EmailOptions
{
    public const string SectionName = "Email";

    public string SmtpHost { get; set; } = "localhost";

    public int SmtpPort { get; set; } = 1025;

    /// <summary>Để trống khi SMTP không yêu cầu đăng nhập (Mailpit, MailHog...).</summary>
    public string Username { get; set; } = string.Empty;

    public string Password { get; set; } = string.Empty;

    /// <summary>Bật STARTTLS/SSL. Mailpit chạy local thì để false.</summary>
    public bool UseSsl { get; set; }

    public string FromAddress { get; set; } = "no-reply@supperapp.local";

    public string FromName { get; set; } = "SupperApp";
}
