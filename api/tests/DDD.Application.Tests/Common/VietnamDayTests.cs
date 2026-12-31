using DDD.Common;

namespace DDD.Application.Tests.Common;

public class VietnamDayTests
{
    [Theory]
    // 23:59 ngày 31 ở Việt Nam.
    [InlineData("2026-12-31T16:59:00Z", "2026-12-31T17:00:00Z")]
    // Đã sang ngày 1 ở Việt Nam dù UTC vẫn là 31.
    [InlineData("2026-12-31T17:00:00Z", "2027-01-01T17:00:00Z")]
    public void Ranh_gioi_ngay_theo_gio_viet_nam(string now, string expected)
    {
        var actual = VietnamDay.StartOfTomorrowUtc(DateTimeOffset.Parse(now).UtcDateTime);

        Assert.Equal(DateTimeOffset.Parse(expected).UtcDateTime, actual);
        Assert.Equal(DateTimeKind.Utc, actual.Kind);
    }
}
