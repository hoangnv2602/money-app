using DDD.Localization;

namespace DDD.Notifications;

/// <summary>Gộp các thay đổi của một người trong một ví thành một câu thông báo.</summary>
public static class WalletActivityMessage
{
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
        var verb = kinds.Count > 1 ? Lang.Pick("thay đổi", "changed") : Verb(kinds[0]);

        // Nhiều giao dịch thì chỉ nói số lượng: cộng khoản thu với khoản chi ra một con số
        // không ai hiểu.
        return changes.Count == 1
            ? Lang.Pick(
                $"{actorName} đã {verb} {Describe(changes[0], currency)}",
                $"{actorName} {verb} {Describe(changes[0], currency)}")
            : Lang.Pick($"{actorName} đã {verb} {changes.Count} giao dịch", $"{actorName} {verb} {changes.Count} transactions");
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
        WalletActivityKind.Created => Lang.Pick("ghi", "added"),
        WalletActivityKind.Updated => Lang.Pick("sửa", "edited"),
        _ => Lang.Pick("xoá", "deleted")
    };

    private static string Describe(WalletActivity activity, string currency)
    {
        if (activity.SignedAmount is not { } signed) return Lang.Pick("một khoản chuyển tiền", "a transfer");

        var sign = signed < 0 ? "-" : "+";
        var amount = sign + PushMoney.Format(Math.Abs(signed), currency);

        return string.IsNullOrWhiteSpace(activity.Description)
            ? amount
            : $"{amount} · {activity.Description.Trim()}";
    }
}
