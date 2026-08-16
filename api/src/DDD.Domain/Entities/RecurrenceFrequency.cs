namespace DDD.Domain.Entities;

/// <summary>
/// Chu kỳ lặp của <see cref="RecurringRule"/>. Thay cho cách cũ lưu "số ngày" —
/// 30 ngày không phải một tháng, nên hoá đơn "ngày 5 hàng tháng" sẽ trôi dần sang
/// ngày 4, ngày 3... sau vài tháng.
/// </summary>
public enum RecurrenceFrequency
{
    Daily = 1,
    Weekly = 2,
    BiWeekly = 3,
    Monthly = 4,
    Quarterly = 5,
    Yearly = 6
}

public static class RecurrenceFrequencyExtensions
{
    /// <summary>Chu kỳ tính theo tháng thì mốc lặp là ngày trong tháng, không phải số ngày.</summary>
    public static bool IsMonthBased(this RecurrenceFrequency frequency)
        => frequency is RecurrenceFrequency.Monthly
            or RecurrenceFrequency.Quarterly
            or RecurrenceFrequency.Yearly;

    public static string DisplayName(this RecurrenceFrequency frequency) => frequency switch
    {
        RecurrenceFrequency.Daily => "Hàng ngày",
        RecurrenceFrequency.Weekly => "Hàng tuần",
        RecurrenceFrequency.BiWeekly => "Hai tuần một lần",
        RecurrenceFrequency.Monthly => "Hàng tháng",
        RecurrenceFrequency.Quarterly => "Hàng quý",
        RecurrenceFrequency.Yearly => "Hàng năm",
        _ => "Khác"
    };
}
