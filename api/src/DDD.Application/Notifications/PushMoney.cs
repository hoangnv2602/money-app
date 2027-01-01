using DDD.Localization;

namespace DDD.Notifications;

/// <summary>Viết số tiền trong thông báo giống cách app hiển thị: "1.250.000 đ", "40,5 USD"; tiếng Anh thì "40.5 USD".</summary>
public static class PushMoney
{
    public static string Format(decimal amount, string currency) =>
        $"{amount.ToString("#,0.##", Lang.Numbers)} {(currency == "VND" ? "đ" : currency)}";
}
