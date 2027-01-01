using DDD.Common;

namespace DDD.Application.Tests.Common;

public class DayZoneTests
{
    private static DateTime Utc(string value) => DateTimeOffset.Parse(value).UtcDateTime;

    [Theory]
    // 23:59 ngày 31 ở Việt Nam.
    [InlineData("Asia/Ho_Chi_Minh", "2026-12-31T16:59:00Z", "2026-12-31T17:00:00Z")]
    // Đã sang ngày 1 ở Việt Nam dù UTC vẫn là 31.
    [InlineData("Asia/Ho_Chi_Minh", "2026-12-31T17:00:00Z", "2027-01-01T17:00:00Z")]
    // Cùng lúc đó ở New York vẫn là trưa ngày 31.
    [InlineData("America/New_York", "2026-12-31T17:00:00Z", "2027-01-01T05:00:00Z")]
    // Ngày 8/3/2026 ở New York chỉ dài 23 tiếng.
    [InlineData("America/New_York", "2026-03-08T12:00:00Z", "2026-03-09T04:00:00Z")]
    // Santiago vào giờ mùa hè đúng nửa đêm: ngày 6/9/2026 bắt đầu lúc 1 giờ.
    [InlineData("America/Santiago", "2026-09-05T12:00:00Z", "2026-09-06T04:00:00Z")]
    public void Ngay_mai_bat_dau_theo_gio_cua_nguoi_dung(string zone, string now, string expected)
    {
        var actual = DayZone.Of(zone).StartOfTomorrowUtc(Utc(now));

        Assert.Equal(Utc(expected), actual);
        Assert.Equal(DateTimeKind.Utc, actual.Kind);
    }

    [Fact]
    public void Gio_lap_lai_lay_lan_dau() => Assert.Equal(
        Utc("2026-11-01T05:30:00Z"), DayZone.Of("America/New_York").ToUtc(new DateTime(2026, 11, 1, 1, 30, 0)));

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("SE Asia Standard Time")]
    [InlineData("Mars/Olympus")]
    [InlineData("../../etc/passwd")]
    public void Ten_la_thi_dung_gio_viet_nam(string? id)
    {
        Assert.False(DayZone.IsKnown(id));
        Assert.Same(DayZone.Vietnam, DayZone.Of(id));
    }

    [Theory]
    // Chrome vẫn báo tên cũ này cho Việt Nam.
    [InlineData("Asia/Saigon")]
    [InlineData("America/Argentina/Buenos_Aires")]
    [InlineData("Etc/GMT+5")]
    [InlineData("UTC")]
    public void Nhan_cac_ten_trinh_duyet_hay_gui(string id) => Assert.Equal(id, DayZone.Of(id).Id);
}
