namespace DDD.Common;

/// <summary>
/// Tháng tài chính bắt đầu từ ngày <paramref name="StartDay"/>, cho người nhận lương ngày 25 muốn xem từ 25
/// tới 24. Gọi tên theo ngày đầu: 25/12 - 24/1 là tháng 12.
/// </summary>
public readonly record struct FinancialMonth(int Year, int Month, int StartDay = 1)
{
    /// <summary>Tháng nào cũng có ngày 28; từ 29 trở đi thì tháng 2 không có.</summary>
    public const int MaxStartDay = 28;

    public DateOnly First => new(Year, Month, StartDay);
    public DateOnly Next => First.AddMonths(1);

    /// <summary>Hai mốc theo giờ Việt Nam, tính bằng UTC. Mốc sau so bằng "nhỏ hơn".</summary>
    public DateTime FromUtc => VietnamDay.StartUtc(First);
    public DateTime BeforeUtc => VietnamDay.StartUtc(Next);

    public FinancialMonth Previous
    {
        get
        {
            var day = First.AddMonths(-1);
            return new FinancialMonth(day.Year, day.Month, StartDay);
        }
    }

    public static FinancialMonth Of(DateOnly day, int startDay)
    {
        EnsureStartDay(startDay);
        var first = new DateOnly(day.Year, day.Month, startDay);
        if (day < first) first = first.AddMonths(-1);
        return new FinancialMonth(first.Year, first.Month, startDay);
    }

    public static void EnsureStartDay(int startDay)
    {
        if (startDay is < 1 or > MaxStartDay)
            throw new ArgumentException($"Ngày bắt đầu tháng phải từ 1 đến {MaxStartDay}.");
    }
}
