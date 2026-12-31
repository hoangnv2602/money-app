namespace DDD.Common;

/// <summary>
/// Ranh giới ngày theo giờ Việt Nam.
///
/// Server chạy giờ UTC, còn app coi "hôm nay" là ngày trên máy người dùng. Cắt theo ngày
/// UTC thì từ 0 giờ tới 7 giờ sáng số dư ở hai bên lệch nhau.
/// </summary>
public static class VietnamDay
{
    private static readonly TimeSpan Offset = TimeSpan.FromHours(7);

    /// <summary>0 giờ ngày mai ở Việt Nam, tính bằng UTC. So sánh bằng "nhỏ hơn".</summary>
    public static DateTime StartOfTomorrowUtc(DateTime utcNow) =>
        DateTime.SpecifyKind((utcNow + Offset).Date.AddDays(1) - Offset, DateTimeKind.Utc);

    /// <summary>0 giờ của một ngày ở Việt Nam, tính bằng UTC.</summary>
    public static DateTime StartUtc(DateOnly day) => day.ToDateTime(TimeOnly.MinValue, DateTimeKind.Utc) - Offset;

    public static DateTime Local(DateTime utc) => utc.Add(Offset);

    public static DateOnly Today(DateTime utcNow) => DateOnly.FromDateTime(Local(utcNow));
}
