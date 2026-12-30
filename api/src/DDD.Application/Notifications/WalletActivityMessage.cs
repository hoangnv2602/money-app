using System.Globalization;

namespace DDD.Notifications;

/// <summary>Gộp các thay đổi của một người trong một ví thành một câu thông báo.</summary>
public static class WalletActivityMessage
{
    // Khai thẳng thay vì lấy theo vi-VN: máy chủ không cài dữ liệu ngôn ngữ thì ra dấu phẩy kiểu Mỹ.
    private static readonly NumberFormatInfo Vietnamese = new()
    {
        NumberGroupSeparator = ".",
        NumberDecimalSeparator = ","
    };

    /// <returns>Null khi rốt cuộc không có gì thay đổi, ví dụ vừa ghi xong đã xoá.</returns>
    public static string? Build(string actorName, string currency, IEnumerable<WalletActivity> activities)
    {
        var changes = activities
            .GroupBy(a => a.TransactionKey)
            .Select(Collapse)
            .OfType<WalletActivity>()
            .ToList();

        if (changes.Count == 0) return null;

        var kinds = changes.Select(c => c.Kind).Distinct().ToList();
        var verb = kinds.Count > 1 ? "thay đổi" : Verb(kinds[0]);

        // Nhiều giao dịch thì chỉ nói số lượng: cộng khoản thu với khoản chi ra một con số
        // không ai hiểu.
        return changes.Count == 1
            ? $"{actorName} đã {verb} {Describe(changes[0], currency)}"
            : $"{actorName} đã {verb} {changes.Count} giao dịch";
    }

    private static WalletActivity? Collapse(IEnumerable<WalletActivity> sameTransaction)
    {
        var steps = sameTransaction.ToList();
        var (first, last) = (steps[0].Kind, steps[^1]);

        return (first, last.Kind) switch
        {
            (WalletActivityKind.Created, WalletActivityKind.Deleted) => null,
            (WalletActivityKind.Created, _) => last with { Kind = WalletActivityKind.Created },
            // Chuyển sang ví khác rồi chuyển về: với người trong ví này chỉ là sửa.
            (_, WalletActivityKind.Created) => last with { Kind = WalletActivityKind.Updated },
            _ => last
        };
    }

    private static string Verb(WalletActivityKind kind) => kind switch
    {
        WalletActivityKind.Created => "ghi",
        WalletActivityKind.Updated => "sửa",
        _ => "xoá"
    };

    private static string Describe(WalletActivity activity, string currency)
    {
        if (activity.SignedAmount is not { } signed) return "một khoản chuyển tiền";

        var sign = signed < 0 ? "-" : "+";
        var unit = currency == "VND" ? "đ" : currency;
        var amount = $"{sign}{Math.Abs(signed).ToString("#,0.##", Vietnamese)} {unit}";

        return string.IsNullOrWhiteSpace(activity.Description)
            ? amount
            : $"{amount} · {activity.Description.Trim()}";
    }
}
