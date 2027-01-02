using System.Net;
using System.Net.Sockets;
using DDD.Exceptions;
using DDD.Localization;

namespace DDD.Auth;

/// <summary>
/// Chặn dò mật khẩu. Đếm theo ba cách vì mỗi cách hở một kiểu: thử nhiều mật khẩu cho một email, một máy thử
/// nhiều email, và nhiều máy cùng thử một email. Bộ đếm nằm trong bộ nhớ nên mỗi instance đếm riêng.
/// </summary>
public class FailedLoginLimiter(TimeProvider clock)
{
    public const int PerEmailAndAddress = 10;

    /// <summary>Cao hơn hẳn: nhà mạng di động cho rất nhiều người dùng chung một địa chỉ.</summary>
    public const int PerAddress = 100;

    /// <summary>Cũng cao, để người lạ khó khoá tài khoản của người khác bằng cách cố tình nhập sai.</summary>
    public const int PerEmail = 100;

    public static readonly TimeSpan Window = TimeSpan.FromMinutes(15);

    private sealed class Counter
    {
        public int Count;
        public DateTimeOffset EndsAt;
    }

    private readonly Dictionary<string, Counter> _counters = [];
    private DateTimeOffset _nextCleanup;

    /// <summary>
    /// Tính lượt này là sai ngay từ đầu, đúng thì <see cref="Succeeded"/> trả lại: đếm sau khi kiểm mật khẩu thì
    /// gửi cùng lúc hàng nghìn lượt là lọt hết.
    /// </summary>
    /// <exception cref="TooManyAttemptsException">Đã sai quá nhiều lần.</exception>
    public void Start(string? email, IPAddress? address)
    {
        var limits = LimitsOf(email, address);
        lock (_counters)
        {
            var now = clock.GetUtcNow();
            RemoveExpired(now);

            if (limits.Any(l => _counters.TryGetValue(l.Key, out var counter) && counter.EndsAt > now && counter.Count >= l.Max))
                throw new TooManyAttemptsException(Lang.Pick(
                    "Bạn đã nhập sai quá nhiều lần. Hãy đợi 15 phút rồi thử lại.",
                    "Too many failed attempts. Please wait 15 minutes, then try again."));

            foreach (var (key, _) in limits)
            {
                if (!_counters.TryGetValue(key, out var counter) || counter.EndsAt <= now)
                    _counters[key] = counter = new Counter { EndsAt = now + Window };
                counter.Count++;
            }
        }
    }

    public void Succeeded(string? email, IPAddress? address)
    {
        var limits = LimitsOf(email, address);
        lock (_counters)
        {
            // Chỉ xoá trắng bộ đếm của đúng email từ đúng máy. Hai bộ kia chỉ trả lại một lượt, không thì kẻ dò
            // xen vào một lần đăng nhập tài khoản của chính mình là được đếm lại từ đầu.
            _counters.Remove(limits[0].Key);
            foreach (var (key, _) in limits.Skip(1))
                if (_counters.TryGetValue(key, out var counter) && counter.Count > 0) counter.Count--;
        }
    }

    private static (string Key, int Max)[] LimitsOf(string? email, IPAddress? address)
    {
        var who = (email ?? string.Empty).Trim().ToLowerInvariant();
        var from = NetworkOf(address);
        return [($"{from}|{who}", PerEmailAndAddress), ($"{from}|", PerAddress), ($"|{who}", PerEmail)];
    }

    /// <summary>Một thuê bao IPv6 có cả dải /64, đếm từng địa chỉ thì đổi địa chỉ là thoát.</summary>
    private static string NetworkOf(IPAddress? address)
    {
        if (address == null) return "?";
        if (address.IsIPv4MappedToIPv6) address = address.MapToIPv4();
        return address.AddressFamily == AddressFamily.InterNetworkV6
            ? Convert.ToHexString(address.GetAddressBytes(), 0, 8)
            : address.ToString();
    }

    private void RemoveExpired(DateTimeOffset now)
    {
        if (now < _nextCleanup) return;
        _nextCleanup = now.AddMinutes(1);
        foreach (var key in _counters.Where(c => c.Value.EndsAt <= now).Select(c => c.Key).ToList()) _counters.Remove(key);
    }
}
