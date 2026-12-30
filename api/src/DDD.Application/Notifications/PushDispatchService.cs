using DDD.Abstractions.Infrastructure;
using DDD.Customers;
using DDD.Devices;
using DDD.RecurringRules;
using DDD.Reminders;
using DDD.WalletShares;
using Microsoft.Extensions.Logging;

namespace DDD.Notifications;

public class PushDispatchService : IPushDispatchService
{
    private readonly IReminderRepository _reminderRepository;
    private readonly IRecurringRuleRepository _recurringRuleRepository;
    private readonly ICustomerDeviceRepository _deviceRepository;
    private readonly IWalletShareRepository _shareRepository;
    private readonly ICustomerRepository _customerRepository;
    private readonly WalletActivityQueue _walletActivity;
    private readonly IPushNotificationService _pushNotificationService;
    private readonly ILogger<PushDispatchService> _logger;

    public PushDispatchService(
        IReminderRepository reminderRepository,
        IRecurringRuleRepository recurringRuleRepository,
        ICustomerDeviceRepository deviceRepository,
        IWalletShareRepository shareRepository,
        ICustomerRepository customerRepository,
        WalletActivityQueue walletActivity,
        IPushNotificationService pushNotificationService,
        ILogger<PushDispatchService> logger)
    {
        _reminderRepository = reminderRepository;
        _recurringRuleRepository = recurringRuleRepository;
        _deviceRepository = deviceRepository;
        _shareRepository = shareRepository;
        _customerRepository = customerRepository;
        _walletActivity = walletActivity;
        _pushNotificationService = pushNotificationService;
        _logger = logger;
    }

    public async Task ProcessDueRemindersAsync(CancellationToken cancellationToken = default)
    {
        var dueReminders = await _reminderRepository.GetPendingAsync(DateTime.UtcNow);

        foreach (var reminder in dueReminders)
        {
            cancellationToken.ThrowIfCancellationRequested();

            await SendToCustomerAsync(
                reminder.CustomerId,
                reminder.Title,
                reminder.Message ?? string.Empty,
                new Dictionary<string, string>
                {
                    ["type"] = "reminder",
                    ["relatedId"] = reminder.Id.ToString()
                },
                cancellationToken);

            // Đánh dấu đã báo kể cả khi không còn thiết bị nào đăng ký nhận — nếu không,
            // reminder này bị job quét lại mỗi lần chạy mãi mãi.
            await _reminderRepository.MarkAsNotifiedAsync(reminder.Id);
        }
    }

    public async Task NotifyUpcomingRecurringRulesAsync(CancellationToken cancellationToken = default)
    {
        var horizon = DateTime.UtcNow.AddDays(1);
        var upcomingRules = await _recurringRuleRepository.GetUpcomingUnnotifiedAsync(horizon);

        foreach (var rule in upcomingRules)
        {
            cancellationToken.ThrowIfCancellationRequested();

            await SendToCustomerAsync(
                rule.CustomerId,
                "Giao dịch định kỳ sắp đến hạn",
                $"{rule.Description} sẽ tự động ghi nhận vào {rule.NextRunDate:dd/MM/yyyy}.",
                new Dictionary<string, string>
                {
                    ["type"] = "recurring_rule",
                    ["relatedId"] = rule.Id.ToString()
                },
                cancellationToken);

            rule.LastNotifiedAt = rule.NextRunDate;
            await _recurringRuleRepository.UpdateAsync(rule);
        }
    }

    public async Task NotifyWalletActivityAsync(CancellationToken cancellationToken = default)
    {
        foreach (var shareId in _walletActivity.TakeShares().Distinct())
        {
            cancellationToken.ThrowIfCancellationRequested();
            await ContinueOnErrorAsync(() => NotifyShareAsync(shareId, cancellationToken));
        }

        foreach (var group in _walletActivity.TakeActivities().GroupBy(a => (a.WalletId, a.ActorId)))
        {
            cancellationToken.ThrowIfCancellationRequested();
            await ContinueOnErrorAsync(
                () => NotifyTransactionsAsync(group.Key.WalletId, group.Key.ActorId, group, cancellationToken));
        }
    }

    /// <summary>Đã lấy khỏi hàng chờ là không còn lần sau, nên một ví hỏng không được kéo theo ví khác.</summary>
    private async Task ContinueOnErrorAsync(Func<Task> notify)
    {
        try
        {
            await notify();
        }
        catch (Exception ex) when (ex is not OperationCanceledException)
        {
            _logger.LogError(ex, "Không báo được một thay đổi ở ví dùng chung.");
        }
    }

    private async Task NotifyShareAsync(Guid shareId, CancellationToken cancellationToken)
    {
        // Đọc lại lúc gửi: lời mời có thể vừa bị thu hồi, ví có thể vừa bị xoá.
        var share = await _shareRepository.GetByIdAsync(shareId);
        if (share?.Wallet is not { } wallet) return;

        if (share.AcceptedAt.HasValue)
        {
            await SendToCustomerAsync(
                wallet.CustomerId,
                wallet.Name,
                $"{share.Customer?.FullName ?? share.InvitedEmail} đã đồng ý dùng chung ví",
                WalletData(wallet.Id),
                cancellationToken);
            return;
        }

        // Chưa xác minh thì chưa chắc người này giữ hộp thư được mời, không được cho biết gì.
        var invited = await _customerRepository.GetVerifiedByEmailAsync(share.InvitedEmail);
        if (invited is null) return;

        await SendToCustomerAsync(
            invited.Id,
            "Lời mời dùng chung ví",
            $"{wallet.Customer?.FullName} mời bạn dùng chung ví {wallet.Name}",
            new Dictionary<string, string> { ["type"] = "wallet_invitation", ["relatedId"] = share.Id.ToString() },
            cancellationToken);
    }

    private async Task NotifyTransactionsAsync(
        Guid walletId, Guid actorId, IEnumerable<WalletActivity> activities, CancellationToken cancellationToken)
    {
        // Danh sách người nhận lấy lúc gửi: ai vừa bị gỡ khỏi ví thì không được biết nữa.
        var members = (await _shareRepository.GetByWalletAsync(walletId))
            .Where(s => s.AcceptedAt.HasValue && s.CustomerId.HasValue)
            .ToList();

        if (members.FirstOrDefault()?.Wallet is not { } wallet) return;

        var names = await _customerRepository.GetNamesAsync([actorId]);
        var body = WalletActivityMessage.Build(
            names.GetValueOrDefault(actorId, "Tài khoản đã xoá"), wallet.Currency, activities);
        if (body is null) return;

        var recipients = members.Select(s => s.CustomerId!.Value).Append(wallet.CustomerId)
            .Where(id => id != actorId)
            .Distinct();

        foreach (var recipient in recipients)
            await SendToCustomerAsync(recipient, wallet.Name, body, WalletData(walletId), cancellationToken);
    }

    private static Dictionary<string, string> WalletData(Guid walletId) =>
        new() { ["type"] = "shared_wallet", ["relatedId"] = walletId.ToString() };

    private async Task SendToCustomerAsync(
        Guid customerId,
        string title,
        string body,
        IDictionary<string, string> data,
        CancellationToken cancellationToken)
    {
        var devices = await _deviceRepository.GetActiveByCustomerIdAsync(customerId);
        var tokens = devices
            .Where(d => !string.IsNullOrWhiteSpace(d.FcmToken))
            .Select(d => d.FcmToken!)
            .ToList();

        if (tokens.Count == 0)
        {
            _logger.LogDebug(
                "Bỏ qua gửi push \"{Title}\" cho khách hàng {CustomerId}: không có thiết bị nào đăng ký nhận.",
                title, customerId);
            return;
        }

        await _pushNotificationService.SendToDeviceTokensAsync(tokens, title, body, data, cancellationToken);
    }
}
