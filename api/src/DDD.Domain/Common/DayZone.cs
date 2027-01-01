using System.Diagnostics.CodeAnalysis;
using System.Text.RegularExpressions;

namespace DDD.Common;

/// <summary>
/// Ranh giới ngày theo múi giờ của một người dùng.
///
/// Server chạy giờ UTC, còn app coi "hôm nay" là ngày trên máy người dùng. Cắt ngày theo giờ khác với máy
/// của họ thì số dư và báo cáo ở hai bên lệch nhau trong vài tiếng quanh nửa đêm.
/// </summary>
public sealed partial class DayZone
{
    /// <summary>Dùng khi chưa biết người dùng ở đâu, và cho giờ do ngân hàng Việt Nam gửi.</summary>
    public static readonly DayZone Vietnam = new("Asia/Ho_Chi_Minh");

    private readonly TimeZoneInfo _zone;

    private DayZone(string id)
    {
        _zone = TimeZoneInfo.FindSystemTimeZoneById(id);
        Id = id;
    }

    /// <summary>
    /// Tên IANA, ví dụ "America/New_York". Đừng đưa vào câu SQL: Postgres có thể không biết các tên cũ mà trình
    /// duyệt vẫn gửi.
    /// </summary>
    public string Id { get; }

    public static DayZone Of(string? id) => IsKnown(id) ? new DayZone(id) : Vietnam;

    /// <summary>
    /// Chỉ nhận tên IANA: tên kiểu Windows thì tuỳ máy chủ mà .NET hiểu hay không.
    /// </summary>
    public static bool IsKnown([NotNullWhen(true)] string? id) =>
        id is { Length: <= MaxIdLength } && IanaName().IsMatch(id) && TimeZoneInfo.TryFindSystemTimeZoneById(id, out _);

    public const int MaxIdLength = 64;

    /// <summary>0 giờ ngày mai, tính bằng UTC. So sánh bằng "nhỏ hơn".</summary>
    public DateTime StartOfTomorrowUtc(DateTime utcNow) => StartUtc(Today(utcNow).AddDays(1));

    /// <summary>Lúc bắt đầu một ngày, tính bằng UTC.</summary>
    public DateTime StartUtc(DateOnly day) => ToUtc(day.ToDateTime(TimeOnly.MinValue));

    public DateTime Local(DateTime utc) =>
        TimeZoneInfo.ConvertTimeFromUtc(DateTime.SpecifyKind(utc, DateTimeKind.Utc), _zone);

    public DateOnly Today(DateTime utcNow) => DateOnly.FromDateTime(Local(utcNow));

    /// <summary>
    /// Đổi giờ địa phương sang UTC. Giờ bị nhảy qua lúc vào giờ mùa hè thì lấy giờ ngay sau đó; giờ lặp lại
    /// hai lần lúc hết giờ mùa hè thì lấy lần đầu.
    /// </summary>
    public DateTime ToUtc(DateTime local)
    {
        local = DateTime.SpecifyKind(local, DateTimeKind.Unspecified);
        var offset = _zone.IsInvalidTime(local) ? _zone.GetUtcOffset(local.AddHours(-3))
            : _zone.IsAmbiguousTime(local) ? _zone.GetAmbiguousTimeOffsets(local).Max()
            : _zone.GetUtcOffset(local);

        return DateTime.SpecifyKind(local - offset, DateTimeKind.Utc);
    }

    [GeneratedRegex(@"^(UTC|[A-Za-z_]+(/[A-Za-z0-9_+\-]+){1,2})$")]
    private static partial Regex IanaName();
}
