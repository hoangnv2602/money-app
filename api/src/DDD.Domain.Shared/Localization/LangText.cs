using System.Globalization;
using System.Runtime.CompilerServices;
using System.Text;

namespace DDD.Localization;

/// <summary>
/// Một câu có thể kèm giá trị. Viết <c>$"Còn {x} ngày"</c> như thường; kiểu này giữ riêng mẫu câu (<c>"Còn {0} ngày"</c>)
/// và giá trị, vì các thứ tiếng khác tra bản dịch theo mẫu câu tiếng Anh, không tra theo câu đã điền số.
/// </summary>
[InterpolatedStringHandler]
public readonly struct LangText
{
    private readonly StringBuilder? _template;
    private readonly List<string>? _values;
    private readonly string? _text;

    public LangText(int literalLength, int formattedCount)
    {
        _template = new StringBuilder(literalLength + formattedCount * 3);
        _values = new List<string>(formattedCount);
    }

    private LangText(string text) => _text = text;

    public static implicit operator LangText(string text) => new(text);

    public void AppendLiteral(string text) => _template!.Append(text);

    public void AppendFormatted<T>(T value, string? format = null)
    {
        _template!.Append('{').Append(_values!.Count).Append('}');
        _values.Add(value is IFormattable formattable
            ? formattable.ToString(format, CultureInfo.InvariantCulture)
            : value?.ToString() ?? "");
    }

    public string Template => _text ?? _template!.ToString();

    /// <summary>Điền giá trị vào <paramref name="template"/>, là mẫu của câu này hoặc bản dịch của nó.</summary>
    internal string Fill(string template)
    {
        if (_values is not { Count: > 0 }) return template;

        // Thay một lượt: thay lần lượt thì giá trị người dùng gõ "{1}" sẽ bị điền tiếp.
        var result = new StringBuilder(template.Length + 32);
        for (var i = 0; i < template.Length; i++)
        {
            var close = template[i] == '{' ? template.IndexOf('}', i) : -1;
            if (close > 0 && int.TryParse(template.AsSpan(i + 1, close - i - 1), out var index) && index < _values.Count)
            {
                result.Append(_values[index]);
                i = close;
            }
            else result.Append(template[i]);
        }
        return result.ToString();
    }

    public override string ToString() => Fill(Template);
}
