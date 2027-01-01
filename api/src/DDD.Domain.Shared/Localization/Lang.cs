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

    private static bool IsEnglish => Current == English;

    public static string Pick(string vietnamese, string english) => IsEnglish ? english : vietnamese;

    /// <summary>"12/03/2027", hoặc "Mar 12, 2027": ghi tháng bằng chữ vì mỗi nước nói tiếng Anh viết ngày tháng một thứ tự.</summary>
    public static string Date(DateOnly date) =>
        date.ToString(IsEnglish ? "MMM d, yyyy" : "dd/MM/yyyy", CultureInfo.InvariantCulture);

    public static string Date(DateTime date) => Date(DateOnly.FromDateTime(date));

    public static string ShortDate(DateTime date) =>
        date.ToString(IsEnglish ? "MMM d" : "dd/MM", CultureInfo.InvariantCulture);

    /// <summary>Tên có sẵn của hệ thống (danh mục, gói); tên người dùng tự đặt thì giữ nguyên.</summary>
    public static string Name(string name) => IsEnglish && SystemNames.English.TryGetValue(name, out var english) ? english : name;

    /// <summary>
    /// Đọc header Accept-Language. Chỉ xét thứ tiếng đứng đầu, thứ tiếng nào khác tiếng Việt thì dùng tiếng Anh.
    /// Null khi không gửi hoặc gửi "*".
    /// </summary>
    public static string? Parse(string? acceptLanguage)
    {
        var first = acceptLanguage?.Split(',', ';')[0].Trim();
        if (string.IsNullOrEmpty(first) || !char.IsAsciiLetter(first[0])) return null;

        return first.Split('-', '_')[0].Equals(Vietnamese, StringComparison.OrdinalIgnoreCase) ? Vietnamese : English;
    }

    /// <summary>Đổi ngôn ngữ cho tới khi huỷ giá trị trả về.</summary>
    public static IDisposable Use(string? language)
    {
        var previous = Override.Value;
        Override.Value = language == English ? English : Vietnamese;
        return new Restore(previous);
    }

    private sealed class Restore(string? previous) : IDisposable
    {
        public void Dispose() => Override.Value = previous;
    }
}
