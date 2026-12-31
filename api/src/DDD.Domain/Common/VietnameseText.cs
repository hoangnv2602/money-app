namespace DDD.Common;

/// <summary>
/// So chữ tiếng Việt, cùng cách với <c>VietnameseText</c> bên app. Dùng bảng chữ chứ không dùng
/// <c>string.Normalize</c>: API bật <c>InvariantGlobalization</c> nên hàm đó không tách được dấu.
/// </summary>
public static class VietnameseText
{
    private static readonly Dictionary<char, char> Plain = new (char Plain, string Accented)[]
        {
            ('a', "àáảãạăằắẳẵặâầấẩẫậ"),
            ('e', "èéẻẽẹêềếểễệ"),
            ('i', "ìíỉĩị"),
            ('o', "òóỏõọôồốổỗộơờớởỡợ"),
            ('u', "ùúủũụưừứửữự"),
            ('y', "ỳýỷỹỵ"),
            ('d', "đ")
        }
        .SelectMany(group => group.Accented.Select(c => (Accented: c, group.Plain)))
        .ToDictionary(pair => pair.Accented, pair => pair.Plain);

    /// <summary>Chữ thường, bỏ dấu: "Cà phê Đen" thành "ca phe den".</summary>
    public static string Fold(string text) =>
        string.Concat(text.ToLowerInvariant().Select(c => Plain.GetValueOrDefault(c, c)));

    /// <summary>Gõ không dấu thì bỏ qua dấu khi so; đã gõ dấu thì phải khớp dấu.</summary>
    public static bool Contains(IEnumerable<string?> texts, string keyword)
    {
        var needle = keyword.Trim().ToLowerInvariant();
        var plain = Fold(needle) == needle;

        return texts.Any(text => text != null
            && (plain ? Fold(text) : text.ToLowerInvariant()).Contains(needle, StringComparison.Ordinal));
    }
}
