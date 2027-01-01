using System.Globalization;
using DDD.Localization;

namespace DDD.Notifications;

/// <summary>Viết số tiền trong thông báo giống cách app hiển thị: "1.250.000 đ", "40,5 USD"; tiếng Anh thì "40.5 USD".</summary>
public static class PushMoney
{
    // Khai thẳng thay vì lấy theo vi-VN: máy chủ không cài dữ liệu ngôn ngữ thì ra dấu phẩy kiểu Mỹ.
    private static readonly NumberFormatInfo Vietnamese = new()
    {
        NumberGroupSeparator = ".",
        NumberDecimalSeparator = ","
    };

    public static string Format(decimal amount, string currency)
    {
        var format = Lang.Current == Lang.English ? NumberFormatInfo.InvariantInfo : Vietnamese;
        return $"{amount.ToString("#,0.##", format)} {(currency == "VND" ? "đ" : currency)}";
    }
}
