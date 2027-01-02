using System.Net;
using DDD.Auth;
using DDD.Exceptions;

namespace DDD.Application.Tests.Auth;

public class FailedLoginLimiterTests
{
    private sealed class Clock : TimeProvider
    {
        public DateTimeOffset Now = new(2027, 1, 2, 0, 0, 0, TimeSpan.Zero);
        public override DateTimeOffset GetUtcNow() => Now;
    }

    private static readonly IPAddress Home = IPAddress.Parse("203.0.113.5");

    private readonly Clock _clock = new();
    private readonly FailedLoginLimiter _limiter;

    public FailedLoginLimiterTests() => _limiter = new FailedLoginLimiter(_clock);

    private void Fail(int times, string email = "an@example.com", IPAddress? from = null)
    {
        for (var i = 0; i < times; i++) _limiter.Start(email, from ?? Home);
    }

    private bool IsBlocked(string email = "an@example.com", IPAddress? from = null)
    {
        try { _limiter.Start(email, from ?? Home); return false; }
        catch (TooManyAttemptsException) { return true; }
    }

    [Fact]
    public void Sai_qua_muoi_lan_thi_chan_va_het_muoi_lam_phut_thi_mo()
    {
        Fail(FailedLoginLimiter.PerEmailAndAddress);

        Assert.True(IsBlocked());
        Assert.True(IsBlocked(" AN@example.com "));
        Assert.False(IsBlocked("binh@example.com"));
        Assert.False(IsBlocked(from: IPAddress.Parse("198.51.100.7")));

        _clock.Now += FailedLoginLimiter.Window;
        Assert.False(IsBlocked());
    }

    [Fact]
    public void Dang_nhap_dung_thi_dem_lai_tu_dau()
    {
        Fail(FailedLoginLimiter.PerEmailAndAddress);
        _limiter.Succeeded("an@example.com", Home);

        Assert.False(IsBlocked());
    }

    [Fact]
    public void Mot_may_thu_nhieu_email_thi_bi_chan_du_xen_mot_lan_dung()
    {
        for (var i = 0; i < FailedLoginLimiter.PerAddress; i++) Fail(1, $"nguoi{i}@example.com");
        Assert.True(IsBlocked("moi@example.com"));

        _limiter.Succeeded("nguoi1@example.com", Home);
        Fail(1, "moi@example.com");
        Assert.True(IsBlocked("moi2@example.com"));
    }

    [Fact]
    public void Nhieu_may_cung_thu_mot_email_thi_bi_chan()
    {
        for (var i = 0; i < FailedLoginLimiter.PerEmail; i++) Fail(1, from: IPAddress.Parse($"198.51.100.{i}"));

        Assert.True(IsBlocked());
    }

    [Fact]
    public void Doi_dia_chi_trong_cung_dai_ipv6_van_bi_chan()
    {
        for (var i = 1; i <= FailedLoginLimiter.PerEmailAndAddress; i++) Fail(1, from: IPAddress.Parse($"2001:db8:1:2::{i}"));

        Assert.True(IsBlocked(from: IPAddress.Parse("2001:db8:1:2::ffff")));
        Assert.False(IsBlocked(from: IPAddress.Parse("2001:db8:1:3::1")));
    }
}
