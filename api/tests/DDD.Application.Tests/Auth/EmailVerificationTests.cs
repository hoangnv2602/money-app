using DDD.Abstractions;
using DDD.Abstractions.Infrastructure;
using DDD.Auth;
using DDD.Customers;
using NSubstitute;

namespace DDD.Application.Tests.Auth;

public class EmailVerificationTests
{
    private readonly Customer _me = new() { Email = "Lan@Example.com", FullName = "Lan" };
    private readonly ICustomerRepository _customers = Substitute.For<ICustomerRepository>();
    private readonly IEmailVerificationCodeRepository _codes = Substitute.For<IEmailVerificationCodeRepository>();
    private readonly IPasswordHasher _hasher = Substitute.For<IPasswordHasher>();
    private readonly IEmailService _email = Substitute.For<IEmailService>();
    private readonly ICurrentUser _currentUser = Substitute.For<ICurrentUser>();

    private const string Key = "lan@example.com";
    private EmailVerificationCode? _saved;
    private string _sentCode = "";

    public EmailVerificationTests()
    {
        _currentUser.CustomerId.Returns(_me.Id);
        _customers.GetByIdAsync(_me.Id).Returns(_me);
        _hasher.Hash(Arg.Any<string>()).Returns(c => "hash:" + c.Arg<string>());
        _hasher.Verify(Arg.Any<string>(), Arg.Any<string>())
            .Returns(c => c.ArgAt<string>(1) == "hash:" + c.ArgAt<string>(0));
        _codes.SaveAsync(Arg.Do<EmailVerificationCode>(c => _saved = c));
        _codes.GetAsync(Key).Returns(_ => _saved);
        _codes.TryUseAttemptAsync(Key, Arg.Any<int>(), Arg.Any<DateTime>()).Returns(true);
        _email.SendVerificationCodeEmailAsync(_me.Email, Arg.Do<string>(c => _sentCode = c), Arg.Any<int>())
            .Returns(true);
    }

    private EmailVerificationService CreateService() =>
        new(_customers, new EmailCodeService(_codes, _hasher, _email), _currentUser);

    private static ConfirmEmailRequest Code(string code) => new() { Code = code };

    [Fact]
    public async Task Gửi_mã_6_số_chỉ_lưu_hash_rồi_nhập_đúng_thì_xác_minh()
    {
        await CreateService().SendCodeAsync();

        Assert.Matches("^[0-9]{6}$", _sentCode);
        Assert.NotEqual(_sentCode, _saved!.CodeHash);

        await CreateService().ConfirmAsync(Code($" {_sentCode} "));

        await _customers.Received(1).MarkEmailVerifiedAsync(_me.Id);
        await _codes.Received(1).DeleteAsync(Key);
    }

    [Fact]
    public async Task Nhập_sai_hoặc_hết_lượt_thì_không_xác_minh()
    {
        await CreateService().SendCodeAsync();

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().ConfirmAsync(Code("khác")));

        _codes.TryUseAttemptAsync(Key, Arg.Any<int>(), Arg.Any<DateTime>()).Returns(false);
        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().ConfirmAsync(Code(_sentCode)));

        await _customers.DidNotReceive().MarkEmailVerifiedAsync(Arg.Any<Guid>());
    }

    [Fact]
    public async Task Xin_lại_ngay_thì_không_gửi_thêm_thư()
    {
        await CreateService().SendCodeAsync();
        var again = await CreateService().SendCodeAsync();

        Assert.InRange(again.ResendAfterSeconds, 1, 60);
        await _email.Received(1).SendVerificationCodeEmailAsync(Arg.Any<string>(), Arg.Any<string>(), Arg.Any<int>());
    }

    [Fact]
    public async Task Quá_10_thư_một_ngày_thì_bị_chặn_và_qua_ngày_thì_đếm_lại()
    {
        var now = DateTime.UtcNow;
        _saved = new EmailVerificationCode
        {
            Email = Key, SendCount = 10, SentAt = now.AddHours(-1), WindowStartedAt = now.AddHours(-5)
        };
        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().SendCodeAsync());

        _saved.WindowStartedAt = now.AddHours(-25);
        await CreateService().SendCodeAsync();
        Assert.Equal(1, _saved.SendCount);
    }

    [Fact]
    public async Task Thư_không_đi_được_thì_báo_lỗi_và_không_tính_lượt()
    {
        _email.SendVerificationCodeEmailAsync(Arg.Any<string>(), Arg.Any<string>(), Arg.Any<int>()).Returns(false);

        await Assert.ThrowsAsync<InvalidOperationException>(() => CreateService().SendCodeAsync());

        Assert.Null(_saved);
    }

    [Fact]
    public async Task Đã_xác_minh_rồi_thì_không_gửi_nữa()
    {
        _me.EmailVerified = true;
        Assert.True((await CreateService().SendCodeAsync()).AlreadyVerified);
        Assert.Empty(_email.ReceivedCalls());
    }
}
