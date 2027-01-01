using System.Globalization;

namespace DDD.Localization;

/// <summary>
/// Chọn câu theo ngôn ngữ của người sẽ đọc nó. Trong một request đó là người gọi; việc chạy nền và thư gửi cho
/// người khác thì bọc trong <see cref="Use"/> với ngôn ngữ của người nhận. Không ai đặt thì là tiếng Việt.
/// </summary>
/// <remarks>
/// Không dùng CurrentUICulture: nó lấy theo máy chủ, nên cùng một việc nền chạy ở máy khác lại ra thứ tiếng khác.
/// </remarks>
public static class Lang
{
    public const string Vietnamese = "vi";
    public const string English = "en";

    private static readonly AsyncLocal<string?> Override = new();

    public static string Current => Override.Value ?? Vietnamese;

    /// <summary>Mã các thứ tiếng app có: tiếng Việt, tiếng Anh và mỗi file trong <c>Messages/</c>.</summary>
    public static IReadOnlyCollection<string> Supported { get; } = [Vietnamese, English, .. LangCatalog.Codes];

    public static bool IsRightToLeft => Current is "ar" or "he";

    /// <summary>Tên thứ tiếng đang dùng, viết bằng chính thứ tiếng đó.</summary>
    public static string NativeName => Current switch
    {
        Vietnamese => "Tiếng Việt",
        English => "English",
        var code => LangCatalog.Of(code)!.Name
    };

    // Khai thẳng thay vì lấy theo vi-VN: máy chủ không cài dữ liệu ngôn ngữ thì ra dấu phẩy kiểu Mỹ.
    private static readonly NumberFormatInfo VietnameseNumbers = new() { NumberGroupSeparator = ".", NumberDecimalSeparator = "," };

    public static NumberFormatInfo Numbers => Current switch
    {
        Vietnamese => VietnameseNumbers,
        English => NumberFormatInfo.InvariantInfo,
        var code => LangCatalog.Of(code)!.Numbers
    };

    /// <summary>Thứ tiếng khác thì tìm bản dịch theo câu tiếng Anh; chưa dịch thì hiện tiếng Anh.</summary>
    public static string Pick(LangText vietnamese, LangText english) => Current switch
    {
        Vietnamese => vietnamese.ToString(),
        English => english.ToString(),
        var code => english.Fill(Translate(code, english.Template))
    };

    private static string Translate(string code, string english) =>
        LangCatalog.Of(code)!.Messages.GetValueOrDefault(english) ?? english;

    /// <summary>"12/03/2027", hoặc "Mar 12, 2027": ghi tháng bằng chữ vì mỗi nước nói tiếng Anh viết ngày tháng một thứ tự.</summary>
    public static string Date(DateOnly date) => date.ToString(Current switch
    {
        Vietnamese => "dd/MM/yyyy",
        English => "MMM d, yyyy",
        var code => LangCatalog.Of(code)!.Date
    }, CultureInfo.InvariantCulture);

    public static string Date(DateTime date) => Date(DateOnly.FromDateTime(date));

    public static string ShortDate(DateTime date) => date.ToString(Current switch
    {
        Vietnamese => "dd/MM",
        English => "MMM d",
        var code => LangCatalog.Of(code)!.ShortDate
    }, CultureInfo.InvariantCulture);

    /// <summary>Tên có sẵn của hệ thống (danh mục, gói); tên người dùng tự đặt thì giữ nguyên.</summary>
    public static string Name(string name) =>
        Current != Vietnamese && SystemNames.English.TryGetValue(name, out var english) ? Pick(name, english) : name;

    /// <summary>
    /// Đọc header Accept-Language. Chỉ xét thứ tiếng đứng đầu, app không có thứ tiếng đó thì dùng tiếng Anh.
    /// Null khi không gửi hoặc gửi "*".
    /// </summary>
    public static string? Parse(string? acceptLanguage)
    {
        var first = acceptLanguage?.Split(',', ';')[0].Trim();
        if (string.IsNullOrEmpty(first) || !char.IsAsciiLetter(first[0])) return null;

        var parts = first.ToLowerInvariant().Split('-', '_');
        var code = parts[0] switch
        {
            "zh" when parts.Any(part => part is "hant" or "tw" or "hk" or "mo") => "zh-Hant",
            // Mã cũ mà Android vẫn báo.
            "in" => "id",
            "iw" => "he",
            var other => other
        };
        return Supported.Contains(code) ? code : English;
    }

    /// <summary>Đổi ngôn ngữ cho tới khi huỷ giá trị trả về.</summary>
    public static IDisposable Use(string? language)
    {
        var previous = Override.Value;
        Override.Value = language is not null && Supported.Contains(language) ? language : Vietnamese;
        return new Restore(previous);
    }

    private sealed class Restore(string? previous) : IDisposable
    {
        public void Dispose() => Override.Value = previous;
    }
}
