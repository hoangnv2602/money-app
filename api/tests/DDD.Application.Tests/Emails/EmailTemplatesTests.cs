using System.Xml.Linq;
using DDD.Infrastructure.Emails;

namespace DDD.Application.Tests.Emails;

public class EmailTemplatesTests
{
    public static TheoryData<EmailContent> All => new()
    {
        EmailTemplates.VerificationCode("012345", 15),
        EmailTemplates.PasswordReset("https://admin.example.com/reset?a=1&token=abc", 60),
        EmailTemplates.WalletInvitation("lan@example.com", "Minh", "Gia đình", canWrite: true),
        EmailTemplates.TransferReported(new("Lan & Minh", "lan@example.com", "Premium năm", 390_000m, "GOIABC", "http://localhost:3000/payments")),
        EmailTemplates.PlanActivated(new("Premium năm", 390_000m, "GOIABC", new DateOnly(2027, 2, 1)))
    };

    /// <summary>Thẻ đóng thiếu thì mỗi hộp thư vỡ một kiểu, mà xem trên trình duyệt vẫn đẹp.</summary>
    [Theory]
    [MemberData(nameof(All))]
    public void Mọi_thư_có_đủ_tiêu_đề_bản_chữ_và_thẻ_đóng_mở_khớp(EmailContent email)
    {
        Assert.NotEmpty(email.Subject);
        Assert.Contains("vui lòng không trả lời", email.Text);
        Assert.DoesNotContain("<", email.Text);

        var xml = email.Html.Replace("<!DOCTYPE html>", "").Replace("&nbsp;", " ").Replace("<br>", "<br/>");
        XDocument.Parse(System.Text.RegularExpressions.Regex.Replace(xml, "<meta ([^>]*)>", "<meta $1/>"));
    }

    [Fact]
    public void Mã_và_thời_hạn_có_ở_cả_hai_bản()
    {
        var email = EmailTemplates.VerificationCode("012345", 15);

        Assert.StartsWith("012345", email.Subject);
        Assert.All(new[] { email.Html, email.Text }, body =>
        {
            Assert.Contains("012345", body);
            Assert.Contains("15 phút", body);
        });
    }

    [Theory]
    [InlineData(60, "1 giờ")]
    [InlineData(120, "2 giờ")]
    [InlineData(90, "90 phút")]
    public void Thư_đặt_lại_mật_khẩu_nói_đúng_thời_hạn_và_giữ_nguyên_liên_kết(int minutes, string expected)
    {
        var email = EmailTemplates.PasswordReset("https://a.example.com/r?x=1&token=abc", minutes);

        Assert.Contains(expected, email.Html);
        Assert.Contains("href=\"https://a.example.com/r?x=1&amp;token=abc\"", email.Html);
        Assert.Contains("https://a.example.com/r?x=1&token=abc", email.Text);
    }

    [Fact]
    public void Tên_người_và_tên_ví_không_chèn_được_thẻ_hay_liên_kết()
    {
        var email = EmailTemplates.WalletInvitation(
            "lan@example.com", "<a href='x'>Minh</a>", "Nhận quà\n\ntại trung-thuong.com", canWrite: false);

        Assert.DoesNotContain("<a ", email.Html);
        Assert.All(new[] { email.Html, email.Text }, body => Assert.DoesNotContain("trung-thuong.com", body));
        Assert.Contains("Nhận quà tại trung-thuong", email.Text);
        Assert.Contains("lan@example.com", email.Html);
        Assert.Contains("Chỉ xem", email.Html);
    }

    [Fact]
    public void Thư_báo_chuyển_khoản_mã_hoá_tên_khách_và_viết_tiền_kiểu_Việt()
    {
        var email = EmailTemplates.TransferReported(
            new("<b>Lan</b>", "lan@example.com", "Premium", 1_390_000m, "GOIABC", "https://admin.example.com/payments"));

        Assert.DoesNotContain("<b>Lan</b>", email.Html);
        Assert.Contains("1.390.000 đ", email.Text);
        Assert.Contains("GOIABC", email.Subject);
    }
}
