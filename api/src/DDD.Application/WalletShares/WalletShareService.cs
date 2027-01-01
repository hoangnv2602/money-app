using DDD.Localization;
using System.Net.Mail;
using DDD.Abstractions.Infrastructure;
using DDD.Common;
using DDD.Customers;
using DDD.Exceptions;
using DDD.Notifications;

namespace DDD.WalletShares;

public class WalletShareService : IWalletShareService
{
    /// <summary>Chặn việc dùng lời mời để rải mail hàng loạt tới địa chỉ lạ.</summary>
    private const int MaxPeoplePerWallet = 10;
    private const int MaxEmailLength = 255;

    private readonly IWalletShareRepository _shareRepository;
    private readonly ICustomerRepository _customerRepository;
    private readonly IEmailService _emailService;
    private readonly WalletActivityQueue _walletActivity;
    private readonly ResourceGuard _guard;

    public WalletShareService(
        IWalletShareRepository shareRepository,
        ICustomerRepository customerRepository,
        IEmailService emailService,
        WalletActivityQueue walletActivity,
        ResourceGuard guard)
    {
        _shareRepository = shareRepository;
        _customerRepository = customerRepository;
        _emailService = emailService;
        _walletActivity = walletActivity;
        _guard = guard;
    }

    public async Task<List<WalletShareDto>> GetByWalletAsync(Guid walletId)
    {
        await _guard.EnsureWalletAsync(walletId);

        return (await _shareRepository.GetByWalletAsync(walletId)).Select(MapToDto).ToList();
    }

    public async Task<WalletShareDto> InviteAsync(Guid walletId, CreateWalletShareRequest request)
    {
        // Chỉ chính chủ ví được mời, kể cả admin cũng không: thư mời đứng tên chủ ví.
        _guard.RequireCustomerId();
        await _guard.EnsureWalletAsync(walletId);

        var email = ParseEmail(request.Email);
        var permission = ParsePermission(request.Permission);

        // Thư mời đứng tên và email của chủ ví, nên email đó phải đúng là của họ.
        var owner = await RequireVerifiedMeAsync();

        if (WalletShare.NormalizeEmail(owner.Email) == email)
            throw new ArgumentException(Lang.Pick(
                "Đây là email của bạn. Hãy nhập email của người muốn chia sẻ.",
                "This is your own email. Enter the email of the person you want to share with."));

        var existing = await _shareRepository.GetByWalletAsync(walletId);

        if (existing.Any(s => s.InvitedEmail == email))
            throw new ArgumentException(Lang.Pick(
                "Email này đã có trong danh sách chia sẻ của ví.",
                "This wallet is already shared with this email."));

        if (existing.Count >= MaxPeoplePerWallet)
            throw new ArgumentException(Lang.Pick(
                $"Mỗi ví chỉ chia sẻ được cho tối đa {MaxPeoplePerWallet} người.",
                $"Each wallet can be shared with up to {MaxPeoplePerWallet} people."));

        var wallet = await _guard.RequireViewableWalletAsync(walletId);
        var share = new WalletShare { WalletId = walletId, InvitedEmail = email, Permission = permission };

        await _shareRepository.AddAsync(share);
        _walletActivity.EnqueueShare(share.Id);

        // Viết theo ngôn ngữ của người mời: tra ngôn ngữ của người nhận là tra xem họ có tài khoản không.
        await _emailService.SendWalletInvitationEmailAsync(
            email, owner.FullName, wallet.Name, permission == WalletSharePermission.Write);

        return MapToDto(share);
    }

    public async Task<WalletShareDto> UpdatePermissionAsync(Guid shareId, UpdateWalletShareRequest request)
    {
        var share = await RequireShareAsync(shareId);
        await _guard.EnsureWalletAsync(share.WalletId);

        share.Permission = ParsePermission(request.Permission);
        await _shareRepository.UpdateAsync(share);

        return MapToDto(share);
    }

    public async Task DeleteAsync(Guid shareId)
    {
        var share = await RequireShareAsync(shareId);

        if (share.CustomerId != _guard.RequireCustomerId() && !await IsInvitedAsync(share))
            await _guard.EnsureWalletAsync(share.WalletId);

        await _shareRepository.DeleteAsync(share);
    }

    public async Task<List<WalletInvitationDto>> GetMyInvitationsAsync()
    {
        var me = await RequireVerifiedMeAsync();
        var shares = await _shareRepository.GetPendingByEmailAsync(WalletShare.NormalizeEmail(me.Email));

        return shares.Select(s => new WalletInvitationDto
        {
            Id = s.Id,
            WalletName = s.Wallet?.Name ?? string.Empty,
            OwnerName = s.Wallet?.Customer?.FullName ?? string.Empty,
            OwnerEmail = s.Wallet?.Customer?.Email ?? string.Empty,
            Permission = (int)s.Permission,
            CreatedAt = s.CreatedAt
        }).ToList();
    }

    public async Task AcceptAsync(Guid shareId)
    {
        await RequireVerifiedMeAsync();
        var share = await RequireShareAsync(shareId);

        if (!await IsInvitedAsync(share))
            throw new ForbiddenAccessException(Lang.Pick(
                "Lời mời này không gửi cho tài khoản của bạn.",
                "This invitation wasn't sent to your account."));

        // Bấm hai lần, hoặc mạng chập chờn gửi lại, thì lần sau không làm gì thêm.
        if (share.AcceptedAt.HasValue) return;

        share.CustomerId = _guard.RequireCustomerId();
        share.AcceptedAt = DateTime.UtcNow;
        await _shareRepository.UpdateAsync(share);
        _walletActivity.EnqueueShare(share.Id);
    }

    public async Task LeaveAsync(Guid walletId)
    {
        var share = await _shareRepository.GetAcceptedAsync(walletId, _guard.RequireCustomerId())
            ?? throw new KeyNotFoundException(Lang.Pick("Bạn không còn dùng chung ví này.", "You no longer share this wallet."));

        await _shareRepository.DeleteAsync(share);
    }

    private async Task<WalletShare> RequireShareAsync(Guid shareId) =>
        await _shareRepository.GetByIdAsync(shareId)
            ?? throw new KeyNotFoundException(Lang.Pick("Lời mời này không còn nữa.", "This invitation is no longer available."));

    private async Task<Customer> RequireMeAsync() =>
        await _customerRepository.GetByIdAsync(_guard.RequireCustomerId())
            ?? throw new KeyNotFoundException(Lang.Pick("Không tìm thấy tài khoản.", "Account not found."));

    /// <summary>
    /// Lời mời gửi theo email, nên phải chắc người này giữ hộp thư đó: ai cũng đăng ký được
    /// bằng email của người khác.
    /// </summary>
    private async Task<Customer> RequireVerifiedMeAsync()
    {
        var me = await RequireMeAsync();
        return me.EmailVerified ? me : throw new EmailNotVerifiedException();
    }

    /// <summary>
    /// Đã có người nhận thì chỉ người đó được tính, dù sau này có tài khoản khác mang
    /// đúng email ấy.
    /// </summary>
    private async Task<bool> IsInvitedAsync(WalletShare share)
    {
        if (share.CustomerId.HasValue) return share.CustomerId == _guard.RequireCustomerId();

        var me = await RequireMeAsync();
        return me.EmailVerified && WalletShare.NormalizeEmail(me.Email) == share.InvitedEmail;
    }

    private static string ParseEmail(string? value)
    {
        var email = WalletShare.NormalizeEmail(value ?? string.Empty);

        if (email.Length == 0)
            throw new ArgumentException(Lang.Pick(
                "Hãy nhập email của người muốn chia sẻ.",
                "Enter the email of the person you want to share with."));

        // So lại Address: MailAddress nhận cả "Tên <a@b.com>", lưu nguyên chuỗi đó thì
        // không bao giờ khớp với email tài khoản nào.
        if (email.Length > MaxEmailLength
            || !MailAddress.TryCreate(email, out var parsed)
            || parsed.Address != email
            || !parsed.Host.Contains('.'))
        {
            throw new ArgumentException(Lang.Pick("Email không hợp lệ.", "Invalid email address."));
        }

        return email;
    }

    private static WalletSharePermission ParsePermission(int value) =>
        Enum.IsDefined(typeof(WalletSharePermission), value)
            ? (WalletSharePermission)value
            : throw new ArgumentException(Lang.Pick("Quyền chia sẻ không hợp lệ.", "Invalid sharing permission."));

    private static WalletShareDto MapToDto(WalletShare share) => new()
    {
        Id = share.Id,
        WalletId = share.WalletId,
        Email = share.InvitedEmail,
        Name = share.AcceptedAt.HasValue ? share.Customer?.FullName : null,
        Permission = (int)share.Permission,
        IsAccepted = share.AcceptedAt.HasValue,
        CreatedAt = share.CreatedAt
    };
}
