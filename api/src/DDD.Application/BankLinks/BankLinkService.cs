using DDD.Localization;
using System.Globalization;
using System.Security.Cryptography;
using System.Text;
using DDD.Abstractions.Infrastructure;
using DDD.Common;
using DDD.Devices;
using DDD.Exceptions;
using DDD.Subscriptions;
using DDD.Wallets;

namespace DDD.BankLinks;

public class BankLinkService : IBankLinkService
{
    private const string Scheme = "Apikey ";
    private const int MaxPending = 200;
    private const int MaxContent = 500;

    private readonly IBankLinkRepository _links;
    private readonly IWalletRepository _wallets;
    private readonly IPlanLimitService _plan;
    private readonly ResourceGuard _guard;
    private readonly ICustomerDeviceRepository _devices;
    private readonly IPushNotificationService _push;

    public BankLinkService(
        IBankLinkRepository links, IWalletRepository wallets, IPlanLimitService plan, ResourceGuard guard,
        ICustomerDeviceRepository devices, IPushNotificationService push)
    {
        _links = links;
        _wallets = wallets;
        _plan = plan;
        _guard = guard;
        _devices = devices;
        _push = push;
    }

    public async Task<List<BankLinkDto>> GetMineAsync() =>
        (await _links.GetByCustomerIdAsync(_guard.RequireCustomerId()))
            .Select(l => ToDto(l, l.Wallet!.Name)).ToList();

    public async Task<BankLinkDto> ConnectAsync(Guid walletId)
    {
        var customerId = _guard.RequireCustomerId();
        await _guard.EnsureWalletAsync(walletId);

        var wallet = (await _wallets.GetByIdAsync(walletId))!;
        if (wallet.Currency != "VND")
            throw new ArgumentException(Lang.Pick(
                "Chỉ liên kết ngân hàng được với ví dùng VND.",
                "Only VND wallets can be linked to a bank."));
        if (!(await _plan.GetAsync(customerId)).IsPremium)
            throw new PlanLimitReachedException(Lang.Pick(
                "Liên kết ngân hàng cần gói Premium.",
                "Bank linking needs a Premium plan."));

        var key = Convert.ToHexString(RandomNumberGenerator.GetBytes(32)).ToLowerInvariant();
        var link = await _links.GetByWalletIdAsync(walletId);
        if (link is null)
        {
            link = new BankLink { WalletId = walletId, KeyHash = Hash(key) };
            await _links.AddAsync(link);
        }
        else
        {
            link.KeyHash = Hash(key);
            await _links.UpdateAsync(link);
        }

        var dto = ToDto(link, wallet.Name);
        dto.Key = key;
        return dto;
    }

    public async Task DisconnectAsync(Guid walletId)
    {
        _guard.RequireCustomerId();
        await _guard.EnsureWalletAsync(walletId);
        if (await _links.GetByWalletIdAsync(walletId) is { } link) await _links.DeleteAsync(link);
    }

    public async Task<List<BankTransactionDto>> GetPendingAsync() =>
        (await _links.GetPendingAsync(_guard.RequireCustomerId(), MaxPending)).Select(t => new BankTransactionDto
        {
            Id = t.Id,
            WalletId = t.BankLink!.WalletId,
            WalletName = t.BankLink.Wallet!.Name,
            BankName = t.BankName,
            IsIncome = t.IsIncome,
            Amount = t.Amount,
            OccurredAt = t.OccurredAt,
            Content = t.Content
        }).ToList();

    public async Task MarkHandledAsync(Guid id)
    {
        _guard.RequireCustomerId();
        var transaction = await _links.GetTransactionAsync(id)
            ?? throw new KeyNotFoundException(Lang.Pick("Không tìm thấy giao dịch ngân hàng.", "Bank transaction not found."));
        await _guard.EnsureWalletAsync(transaction.BankLink!.WalletId);
        await _links.MarkHandledAsync(id);
    }

    public async Task ReceiveInternalAsync(string? authorization, SepayWebhookRequest request)
    {
        var key = authorization?.StartsWith(Scheme, StringComparison.OrdinalIgnoreCase) == true
            ? authorization[Scheme.Length..].Trim()
            : string.Empty;
        var link = key.Length == 0 ? null : await _links.GetByKeyHashAsync(Hash(key));
        if (link is null) throw new UnauthorizedAccessException();

        if (request.Id <= 0 || request.TransferAmount is <= 0 or >= 1_000_000_000_000)
            throw new ArgumentException(Lang.Pick("Giao dịch ngân hàng không hợp lệ.", "Invalid bank transaction."));
        var isIncome = request.TransferType switch
        {
            "in" => true,
            "out" => false,
            _ => throw new ArgumentException(Lang.Pick(
                "Không rõ tiền vào hay tiền ra.",
                "Can't tell whether this is money in or money out."))
        };
        // Mất ngày giờ thì lấy lúc nhận, còn hơn bỏ mất khoản tiền.
        var occurredAt = DateTime.TryParseExact(
            request.TransactionDate, "yyyy-MM-dd HH:mm:ss", CultureInfo.InvariantCulture, DateTimeStyles.None, out var local)
            ? DayZone.Vietnam.ToUtc(local)
            : DateTime.UtcNow;

        var isNew = await _links.AddTransactionAsync(link, new BankTransaction
        {
            BankLinkId = link.Id,
            ExternalId = request.Id.ToString(CultureInfo.InvariantCulture),
            BankName = Cut(request.Gateway, 100),
            IsIncome = isIncome,
            Amount = request.TransferAmount,
            OccurredAt = occurredAt,
            Content = Cut(request.Content, MaxContent)
        });
        if (isNew) await SignalOwnerAsync(link.WalletId);
    }

    private async Task SignalOwnerAsync(Guid walletId)
    {
        if (await _wallets.GetByIdAsync(walletId) is not { } wallet) return;

        var tokens = (await _devices.GetActiveByCustomerIdAsync(wallet.CustomerId))
            .Where(d => !string.IsNullOrWhiteSpace(d.FcmToken))
            .Select(d => d.FcmToken!)
            .ToList();

        // Không chờ: Google chậm thì SePay hết giờ đợi rồi gửi lại khoản này.
        if (tokens.Count > 0) _ = _push.SendSignalAsync(tokens, "bank_transaction");
    }

    private static BankLinkDto ToDto(BankLink link, string walletName) =>
        new() { WalletId = link.WalletId, WalletName = walletName, LastReceivedAt = link.LastReceivedAt };

    private static string Hash(string key) =>
        Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(key))).ToLowerInvariant();

    private static string Cut(string? text, int length)
    {
        var trimmed = (text ?? string.Empty).Replace("\0", "").Trim();
        return trimmed.Length > length ? trimmed[..length] : trimmed;
    }
}
