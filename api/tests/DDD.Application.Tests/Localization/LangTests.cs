using System.Runtime.CompilerServices;
using System.Text.RegularExpressions;
using DDD.Budgets;
using DDD.Infrastructure.Emails;
using DDD.Localization;
using DDD.Notifications;

namespace DDD.Application.Tests.Localization;

public partial class LangTests
{
    [Theory]
    [InlineData("vi", "vi")]
    [InlineData("vi-VN,vi;q=0.9,en;q=0.8", "vi")]
    [InlineData("en-US,en;q=0.9,vi;q=0.8", "en")]
    [InlineData("ja-JP,ja;q=0.9", "ja")]
    [InlineData("zh-CN", "zh")]
    [InlineData("zh-TW", "zh-Hant")]
    [InlineData("zh_Hant", "zh-Hant")]
    [InlineData("is-IS", "en")]
    [InlineData("*", null)]
    [InlineData("", null)]
    [InlineData(null, null)]
    public void Doc_ngon_ngu_tu_header(string? header, string? expected) => Assert.Equal(expected, Lang.Parse(header));

    [Fact]
    public async Task Khong_ai_dat_thi_la_tieng_Viet_va_huy_xong_thi_tro_lai_nhu_cu()
    {
        Assert.Equal("vi", Lang.Current);
        using (Lang.Use("en"))
        {
            await Task.Yield();
            Assert.Equal("en", Lang.Current);
            using (Lang.Use("vi")) Assert.Equal("vi", Lang.Current);
            Assert.Equal("en", Lang.Current);
        }
        Assert.Equal("vi", Lang.Current);
    }

    [Fact]
    public void Thong_bao_ngan_sach_bang_tieng_Anh_dich_ca_ten_danh_muc_co_san()
    {
        var budget = new Budget
        {
            Name = "Ăn uống", Amount = 1_234.5m, Currency = "USD", EndDate = new DateTime(2027, 1, 31, 0, 0, 0, DateTimeKind.Utc)
        };

        using var _ = Lang.Use("en");
        Assert.Equal("Food & drinks budget", BudgetAlertMessage.Title(budget));
        Assert.Equal("81% used, 234.5 USD left until Jan 31.", BudgetAlertMessage.Body(budget, 1_000m));
    }

    [Fact]
    public void Thong_bao_vi_chung_bang_tieng_Anh()
    {
        var activity = new WalletActivity(
            Guid.NewGuid(), Guid.NewGuid(), Guid.NewGuid(), WalletActivityKind.Created, -4.5m, "Coffee");

        using var _ = Lang.Use("en");
        Assert.Equal("Ann added -4.5 USD · Coffee", WalletActivityMessage.Build("Ann", "USD", [activity]));
    }

    [Fact]
    public void Thu_gui_khach_bang_tieng_Anh_khong_sot_chu_tieng_Viet()
    {
        using var _ = Lang.Use("en");
        EmailContent[] emails =
        [
            EmailTemplates.VerificationCode("012345", 15),
            EmailTemplates.PasswordReset("https://example.com/r?token=abc", 60),
            EmailTemplates.WalletInvitation("ann@example.com", "Ann", "Family", canWrite: true),
            EmailTemplates.WalletInvitation("ann@example.com", "Ann", "Family", canWrite: false),
            EmailTemplates.PlanActivated(new("Premium năm", 390_000m, "GOIABC", new DateOnly(2027, 2, 1)))
        ];

        Assert.All(emails, email =>
        {
            var all = string.Join('\n', email.Subject, email.Html, email.Text).Replace("Chi Gọn", "").Replace(" đ", "");
            Assert.DoesNotMatch(VietnameseLetter(), all);
            Assert.Contains("<html lang=\"en\" dir=\"ltr\">", email.Html);
        });
    }

    public static TheoryData<string> OtherLanguages => [.. Lang.Supported.Except(["vi", "en"])];

    [Theory]
    [MemberData(nameof(OtherLanguages))]
    public void Thu_tieng_khac_dich_du_thu_va_dien_dung_gia_tri(string code)
    {
        var english = Render("en");
        var translated = Render(code);

        Assert.Contains($"<html lang=\"{code}\"", translated.Html);
        Assert.Contains("012345", translated.Text);
        Assert.Contains("15", translated.Text);
        Assert.NotEqual(english.Subject, translated.Subject);
        Assert.NotEqual(english.Text, translated.Text);
        Assert.DoesNotContain("{0}", translated.Html + translated.Text + translated.Subject);

        static EmailContent Render(string code)
        {
            using var _ = Lang.Use(code);
            return EmailTemplates.VerificationCode("012345", 15);
        }
    }

    [Fact]
    public void Gia_tri_nguoi_dung_go_khong_bi_dien_tiep()
    {
        using var _ = Lang.Use("en");
        string name = "{1}", wallet = "Cash";
        Assert.Equal("{1} shared Cash", Lang.Pick("", $"{name} shared {wallet}"));
    }

    /// <summary>Viết câu báo lỗi mà quên bản tiếng Anh thì người dùng nước ngoài nhận một câu không đọc được.</summary>
    [Fact]
    public void Moi_cau_bao_loi_deu_co_ban_tieng_Anh()
    {
        var src = Path.GetFullPath(Path.Combine(Path.GetDirectoryName(ThisFile())!, "..", "..", "..", "src"));
        string[] layers = ["DDD.Application", "DDD.Application.Contracts", "DDD.Domain", "DDD.Domain.Shared", "DDD.HttpApi"];

        var missing = layers
            .SelectMany(layer => Directory.EnumerateFiles(Path.Combine(src, layer), "*.cs", SearchOption.AllDirectories))
            .Where(file => !file.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}"))
            .SelectMany(file => HardcodedError().Matches(File.ReadAllText(file))
                .Where(m => VietnameseLetter().IsMatch(m.Value))
                .Select(m => $"{Path.GetFileName(file)}: {m.Value}"))
            .Where(line => !NotForCustomers.Any(line.StartsWith));

        Assert.Empty(missing);
    }

    /// <summary>Câu cho quản trị, cho AI đọc, hoặc lỗi lập trình.</summary>
    private static readonly string[] NotForCustomers =
        ["AdminUserService.cs", "RoleService.cs", "PermissionChecker.cs", "AssistantTools.cs", "SyncService.cs"];

    private static string ThisFile([CallerFilePath] string path = "") => path;

    [GeneratedRegex("[ăâđêôơưàảãáạằẳẵắặầẩẫấậèẻẽéẹềểễếệìỉĩíịòỏõóọồổỗốộờởỡớợùủũúụừửữứựỳỷỹýỵ]", RegexOptions.IgnoreCase)]
    private static partial Regex VietnameseLetter();

    [GeneratedRegex("""(Exception|base)\(\s*\$?"[^"]*""")]
    private static partial Regex HardcodedError();
}
