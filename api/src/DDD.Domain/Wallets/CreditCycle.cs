namespace DDD.Wallets;

/// <summary>Tính kỳ hạn của thẻ tín dụng từ ngày trong tháng.</summary>
public static class CreditCycle
{
    /// <summary>Báo trước hạn trả bấy nhiêu ngày.</summary>
    public const int NoticeDays = 5;

    /// <summary>Hạn trả gần nhất, tính cả hôm nay. Ngày 31 ở tháng ngắn hơn là ngày cuối tháng.</summary>
    public static DateOnly NextDueDate(DateOnly today, int day)
    {
        var due = InMonth(today.Year, today.Month, day);
        if (due >= today) return due;

        var next = today.AddDays(1 - today.Day).AddMonths(1);
        return InMonth(next.Year, next.Month, day);
    }

    private static DateOnly InMonth(int year, int month, int day) =>
        new(year, month, Math.Min(day, DateTime.DaysInMonth(year, month)));
}
