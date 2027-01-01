using System.Globalization;
using System.Text.Json;

namespace DDD.Localization;

/// <summary>
/// Một thứ tiếng ngoài tiếng Việt và tiếng Anh, đọc từ <c>Messages/*.json</c> (sinh từ thư mục <c>i18n/</c> ở gốc repo).
/// Cách viết ngày và số khai trong file chứ không lấy từ CultureInfo, vì server chạy chế độ InvariantGlobalization.
/// </summary>
internal sealed record LangCatalog(
    string Name, string Date, string ShortDate, string Decimal, string Group, Dictionary<string, string> Messages)
{
    private const string Prefix = "Messages.";

    private static readonly Dictionary<string, Lazy<LangCatalog>> All = typeof(LangCatalog).Assembly
        .GetManifestResourceNames()
        .Where(name => name.StartsWith(Prefix, StringComparison.Ordinal))
        .ToDictionary(name => name[Prefix.Length..^".json".Length], name => new Lazy<LangCatalog>(() => Load(name)));

    public static IEnumerable<string> Codes => All.Keys;

    public static LangCatalog? Of(string code) => All.TryGetValue(code, out var catalog) ? catalog.Value : null;

    public NumberFormatInfo Numbers { get; } = new() { NumberDecimalSeparator = Decimal, NumberGroupSeparator = Group };

    private static LangCatalog Load(string resource)
    {
        using var stream = typeof(LangCatalog).Assembly.GetManifestResourceStream(resource)!;
        return JsonSerializer.Deserialize<LangCatalog>(stream, JsonSerializerOptions.Web)!;
    }
}
