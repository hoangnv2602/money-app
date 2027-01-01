using DDD.Abstractions.Infrastructure;

namespace DDD.Application.Tests.Auth;

public class MailSettingsValidatorTests
{
    private const string ResetUrl = "https://admin.example.com/reset-password";

    private static EmailOptions Valid() => new()
    {
        SmtpHost = "smtp.example.com", SmtpPort = 587, UseSsl = true,
        Username = "user", Password = "test-only", FromAddress = "no-reply@example.com"
    };

    [Fact]
    public void Đủ_cấu_hình_thì_không_có_lỗi() => Assert.Empty(MailSettingsValidator.Validate(Valid(), ResetUrl));

    [Theory]
    [InlineData("")]
    [InlineData("http://admin.example.com/reset-password")]
    [InlineData("https://localhost:3000/reset-password")]
    public void Địa_chỉ_đặt_lại_mật_khẩu_phải_là_https_thật(string url) =>
        Assert.Single(MailSettingsValidator.Validate(Valid(), url));

    [Theory]
    [InlineData(null, 0)]
    [InlineData("https://app.example.com/reset-password", 0)]
    [InlineData("http://localhost:3001/reset-password", 1)]
    public void Trang_đặt_lại_mật_khẩu_của_khách_được_bỏ_trống_nhưng_không_được_sai(string? url, int errors) =>
        Assert.Equal(errors, MailSettingsValidator.Validate(Valid(), ResetUrl, url).Count);

    [Fact]
    public void Từng_mục_thiếu_hoặc_sai_đều_bị_báo()
    {
        Assert.Single(MailSettingsValidator.Validate(With(o => o.SmtpHost = ""), ResetUrl));
        Assert.Single(MailSettingsValidator.Validate(With(o => o.FromAddress = "no-reply@supperapp.local"), ResetUrl));
        Assert.Single(MailSettingsValidator.Validate(With(o => o.Password = ""), ResetUrl));
        Assert.Single(MailSettingsValidator.Validate(With(o => o.UseSsl = false), ResetUrl));
    }

    private static EmailOptions With(Action<EmailOptions> change)
    {
        var options = Valid();
        change(options);
        return options;
    }
}
