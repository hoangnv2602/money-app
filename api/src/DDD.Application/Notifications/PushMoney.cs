using System.Globalization;

namespace DDD.Notifications;

/// <summary>Viết số tiền trong thông báo giống cách app hiển thị: "1.250.000 đ", "40,5 USD".</summary>
public static class PushMoney
{
    // Khai thẳng thay vì lấy theo vi-VN: máy chủ không cài dữ liệu ngôn ngữ thì ra dấu phẩy kiểu Mỹ.
    private static readonly NumberFormatInfo Vietnamese = new()
    {
        NumberGroupSeparator = ".",
        NumberDecimalSeparator = ","
    };

    public static string Format(decimal amount, string currency) =>
        $"{amount.ToString("#,0.##", Vietnamese)} {(currency == "VND" ? "đ" : currency)}";
}
