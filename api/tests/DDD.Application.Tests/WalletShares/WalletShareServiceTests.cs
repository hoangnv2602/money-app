using DDD.Abstractions;
using DDD.Abstractions.Infrastructure;
using DDD.Common;
using DDD.Customers;
using DDD.Exceptions;
using DDD.Notifications;
using DDD.Wallets;
using DDD.WalletShares;
using NSubstitute;

namespace DDD.Application.Tests.WalletShares;

public class WalletShareServiceTests
{
    private readonly Customer _owner = new() { Email = "Chu.Vi@Example.com", FullName = "Chủ ví", EmailVerified = true };
    private readonly Customer _guest = new() { Email = "Lan@Example.com", FullName = "Lan", EmailVerified = true };
    private readonly Wallet _wallet;

    private readonly IWalletRepository _wallets = Substitute.For<IWalletRepository>();
    private readonly IWalletShareRepository _shares = Substitute.For<IWalletShareRepository>();
    private readonly ICustomerRepository _customers = Substitute.For<ICustomerRepository>();
    private readonly IEmailService _email = Substitute.For<IEmailService>();
    private readonly WalletActivityQueue _activity = new();
    private readonly ICurrentUser _currentUser = Substitute.For<ICurrentUser>();

    public WalletShareServiceTests()
    {
        _wallet = new Wallet { CustomerId = _owner.Id, Customer = _owner, Name = "Gia đình" };
        _wallets.GetByIdAsync(_wallet.Id).Returns(_wallet);
        _customers.GetByIdAsync(_owner.Id).Returns(_owner);
        _customers.GetByIdAsync(_guest.Id).Returns(_guest);
        _shares.GetByWalletAsync(_wallet.Id).Returns(Array.Empty<WalletShare>());
        SignIn(_owner);
    }

    private void SignIn(Customer customer) => _currentUser.CustomerId.Returns(customer.Id);

    private WalletShareService CreateService() =>
        new(_shares, _customers, _email, _activity, new ResourceGuard(_currentUser, _wallets, _shares));

    private WalletShare ArrangeShare(string email = "lan@example.com", Customer? acceptedBy = null)
    {
        var share = new WalletShare
        {
            WalletId = _wallet.Id, Wallet = _wallet, InvitedEmail = email,
            CustomerId = acceptedBy?.Id, Customer = acceptedBy,
            AcceptedAt = acceptedBy == null ? null : DateTime.UtcNow
        };
        _shares.GetByIdAsync(share.Id).Returns(share);
        _shares.GetByWalletAsync(_wallet.Id).Returns(new[] { share });
        return share;
    }

    private static CreateWalletShareRequest To(string email, int permission = 2) =>
        new() { Email = email, Permission = permission };

    [Fact]
    public async Task Mời_thì_lưu_email_chuẩn_hoá_gửi_mail_và_chưa_cho_quyền()
    {
        var dto = await CreateService().InviteAsync(_wallet.Id, To("  LAN@Example.com "));

        Assert.Equal("lan@example.com", dto.Email);
        Assert.False(dto.IsAccepted);
        await _shares.Received(1).AddAsync(Arg.Is<WalletShare>(s => s.CustomerId == null && s.AcceptedAt == null));
        await _email.Received(1).SendWalletInvitationEmailAsync("lan@example.com", "Chủ ví", "Gia đình", true);
    }

    [Fact]
    public async Task Chưa_xác_minh_email_thì_không_mời_không_thấy_và_không_nhận_được_lời_mời()
    {
        var share = ArrangeShare();
        _owner.EmailVerified = _guest.EmailVerified = false;

        await Assert.ThrowsAsync<EmailNotVerifiedException>(
            () => CreateService().InviteAsync(_wallet.Id, To("khac@example.com")));

        SignIn(_guest);
        await Assert.ThrowsAsync<EmailNotVerifiedException>(() => CreateService().GetMyInvitationsAsync());
        await Assert.ThrowsAsync<EmailNotVerifiedException>(() => CreateService().AcceptAsync(share.Id));
        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().DeleteAsync(share.Id));

        Assert.Null(share.CustomerId);
        Assert.Empty(_email.ReceivedCalls());
        await _shares.DidNotReceive().AddAsync(Arg.Any<WalletShare>());
    }

    /// <summary>Đã có tài khoản hay chưa thì câu trả lời phải giống hệt nhau.</summary>
    [Fact]
    public async Task Mời_không_tra_xem_email_đã_có_tài_khoản_chưa()
    {
        await CreateService().InviteAsync(_wallet.Id, To("lan@example.com"));

        await _customers.DidNotReceive().GetByEmailAsync(Arg.Any<string>());
    }

    [Theory]
    [InlineData("")]
    [InlineData("khong-phai-email")]
    [InlineData("lan@localhost")]
    [InlineData("Lan <lan@example.com>")]
    [InlineData("chu.vi@example.com")]
    public async Task Email_sai_hoặc_của_chính_mình_thì_không_mời(string email)
    {
        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().InviteAsync(_wallet.Id, To(email)));

        await _shares.DidNotReceive().AddAsync(Arg.Any<WalletShare>());
        Assert.Empty(_email.ReceivedCalls());
    }

    [Fact]
    public async Task Mời_trùng_quá_số_người_hoặc_quyền_lạ_thì_bị_từ_chối()
    {
        ArrangeShare();
        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().InviteAsync(_wallet.Id, To("lan@example.com")));
        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().InviteAsync(_wallet.Id, To("an@example.com", 9)));

        _shares.GetByWalletAsync(_wallet.Id).Returns(
            Enumerable.Range(0, 10).Select(i => new WalletShare { InvitedEmail = $"{i}@example.com" }).ToArray());
        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().InviteAsync(_wallet.Id, To("an@example.com")));

        Assert.Empty(_email.ReceivedCalls());
    }

    [Fact]
    public async Task Người_dùng_chung_không_mời_thêm_không_xem_danh_sách_không_đổi_quyền()
    {
        var share = ArrangeShare(acceptedBy: _guest);
        _shares.GetPermissionAsync(_wallet.Id, _guest.Id).Returns(WalletSharePermission.Write);
        SignIn(_guest);

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().InviteAsync(_wallet.Id, To("an@example.com")));
        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().GetByWalletAsync(_wallet.Id));
        await Assert.ThrowsAsync<ForbiddenAccessException>(() =>
            CreateService().UpdatePermissionAsync(share.Id, new UpdateWalletShareRequest { Permission = 2 }));
    }

    [Fact]
    public async Task Tên_chỉ_lộ_ra_sau_khi_người_đó_đồng_ý()
    {
        var share = ArrangeShare();
        share.Customer = _guest;
        Assert.Null(Assert.Single(await CreateService().GetByWalletAsync(_wallet.Id)).Name);

        ArrangeShare(acceptedBy: _guest);
        Assert.Equal("Lan", Assert.Single(await CreateService().GetByWalletAsync(_wallet.Id)).Name);
    }

    [Fact]
    public async Task Đúng_email_thì_đồng_ý_được_không_phân_biệt_hoa_thường()
    {
        var share = ArrangeShare();
        SignIn(_guest);

        await CreateService().AcceptAsync(share.Id);
        await CreateService().AcceptAsync(share.Id);

        Assert.Equal(_guest.Id, share.CustomerId);
        await _shares.Received(1).UpdateAsync(share);
    }

    [Fact]
    public async Task Người_khác_không_nhận_cũng_không_từ_chối_hộ_được()
    {
        var share = ArrangeShare("nguoi.khac@example.com");
        SignIn(_guest);

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().AcceptAsync(share.Id));
        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().DeleteAsync(share.Id));
        await _shares.DidNotReceive().DeleteAsync(Arg.Any<WalletShare>());
    }

    [Fact]
    public async Task Chủ_ví_gỡ_được_và_người_được_mời_từ_chối_được()
    {
        var accepted = ArrangeShare(acceptedBy: _guest);
        await CreateService().DeleteAsync(accepted.Id);
        await _shares.Received(1).DeleteAsync(accepted);

        var pending = ArrangeShare();
        SignIn(_guest);
        await CreateService().DeleteAsync(pending.Id);
        await _shares.Received(1).DeleteAsync(pending);
    }

    [Fact]
    public async Task Rời_ví_mà_không_dùng_chung_thì_báo_không_còn()
    {
        _shares.GetAcceptedAsync(_wallet.Id, _guest.Id).Returns((WalletShare?)null);
        SignIn(_guest);

        await Assert.ThrowsAsync<KeyNotFoundException>(() => CreateService().LeaveAsync(_wallet.Id));
    }
}
