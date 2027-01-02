using DDD.Abstractions.Infrastructure;
using DDD.Budgets;
using DDD.Common;
using DDD.Customers;
using DDD.Devices;
using DDD.Localization;
using DDD.RecurringRules;
using DDD.Reminders;
using DDD.Transactions;
using DDD.Wallets;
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
    private readonly IBudgetRepository _budgetRepository;
    private readonly ITransactionRepository _transactionRepository;
    private readonly IWalletRepository _walletRepository;
    private readonly WalletActivityQueue _walletActivity;
    private readonly IPushNotificationService _pushNotificationService;
    private readonly IAppNotificationRepository _notifications;
    private readonly ILogger<PushDispatchService> _logger;

    public PushDispatchService(
        IReminderRepository reminderRepository,
        IRecurringRuleRepository recurringRuleRepository,
        ICustomerDeviceRepository deviceRepository,
        IWalletShareRepository shareRepository,
        ICustomerRepository customerRepository,
        IBudgetRepository budgetRepository,
        ITransactionRepository transactionRepository,
        IWalletRepository walletRepository,
        WalletActivityQueue walletActivity,
        IPushNotificationService pushNotificationService,
        IAppNotificationRepository notifications,
        ILogger<PushDispatchService> logger)
    {
        _reminderRepository = reminderRepository;
        _recurringRuleRepository = recurringRuleRepository;
        _deviceRepository = deviceRepository;
        _shareRepository = shareRepository;
        _customerRepository = customerRepository;
        _budgetRepository = budgetRepository;
        _transactionRepository = transactionRepository;
        _walletRepository = walletRepository;
        _walletActivity = walletActivity;
        _pushNotificationService = pushNotificationService;
        _notifications = notifications;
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
                () => reminder.Title,
                () => reminder.Message ?? string.Empty,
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

            var runDate = DayZone.Of(rule.Customer?.TimeZone).Local(rule.NextRunDate);
            await SendToCustomerAsync(
                rule.CustomerId,
                () => rule.IsBill
                    ? Lang.Pick("Hoá đơn sắp đến hạn", "Bill due soon")
                    : Lang.Pick("Giao dịch định kỳ sắp đến hạn", "Recurring transaction coming up"),
                () => rule.IsBill
                    ? Lang.Pick(
                        $"{rule.Description} đến hạn trả ngày {Lang.Date(runDate)}.",
                        $"{rule.Description} is due on {Lang.Date(runDate)}.")
                    : Lang.Pick(
                        $"{rule.Description} sẽ tự động ghi nhận vào {Lang.Date(runDate)}.",
                        $"{rule.Description} will be recorded automatically on {Lang.Date(runDate)}."),
                new Dictionary<string, string>
                {
                    ["type"] = rule.IsBill ? "bill" : "recurring_rule",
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
            await ContinueOnErrorAsync(() => NotifyShareAsync(shareId, cancellationToken), "ví dùng chung");
        }

        var activities = _walletActivity.TakeActivities();

        foreach (var group in activities.GroupBy(a => (a.WalletId, a.ActorId)))
        {
            cancellationToken.ThrowIfCancellationRequested();
            await ContinueOnErrorAsync(
                () => NotifyTransactionsAsync(group.Key.WalletId, group.Key.ActorId, group, cancellationToken),
                "ví dùng chung");
        }

        // Không biết máy nào ghi thì không báo: báo nhầm cho chính máy đó còn phiền hơn.
        foreach (var group in activities
                     .Where(a => a.ActorDeviceId != null)
                     .GroupBy(a => (a.ActorId, DeviceId: a.ActorDeviceId!)))
        {
            cancellationToken.ThrowIfCancellationRequested();
            await ContinueOnErrorAsync(
                () => NotifyOwnDevicesAsync(group.Key.ActorId, group.Key.DeviceId, group, cancellationToken),
                "các máy của cùng người dùng");
        }
    }

    public async Task NotifyCreditDueAsync(DateTime now, CancellationToken cancellationToken = default)
    {
        var byZone = (await _walletRepository.GetCreditWalletsWithDueDayAsync())
            .GroupBy(w => w.Customer?.TimeZone);

        foreach (var group in byZone)
            await NotifyCreditDueAsync(now, DayZone.Of(group.Key), group, cancellationToken);
    }

    private async Task NotifyCreditDueAsync(
        DateTime now, DayZone zone, IEnumerable<Wallet> wallets, CancellationToken cancellationToken)
    {
        // Vừa qua nửa đêm là tới ngày báo, nhưng không ai muốn điện thoại kêu lúc đó.
        if (zone.Local(now).Hour < EarliestHour) return;

        var today = zone.Today(now);
        var due = wallets
            .Select(w => (Wallet: w, Date: CreditCycle.NextDueDate(today, w.PaymentDueDay!.Value)))
            .Where(x => x.Date.DayNumber - today.DayNumber <= CreditCycle.NoticeDays
                && x.Wallet.CreditDueNotifiedFor != x.Date)
            .ToList();
        if (due.Count == 0) return;

        var net = await _transactionRepository.GetNetAmountByWalletIdsAsync(due.Select(x => x.Wallet.Id), zone);

        foreach (var (wallet, date) in due)
        {
            cancellationToken.ThrowIfCancellationRequested();

            var owed = -(wallet.InitialBalance + net.GetValueOrDefault(wallet.Id));
            if (owed <= 0) continue;

            await ContinueOnErrorAsync(async () =>
            {
                // Đánh dấu trước rồi mới gửi, cùng lý do với cảnh báo ngân sách.
                if (!await _walletRepository.TryMarkCreditDueNotifiedAsync(wallet.Id, date)) return;

                await SendToCustomerAsync(
                    wallet.CustomerId,
                    () => Lang.Pick($"{wallet.Name} sắp tới hạn trả", $"{wallet.Name} payment due soon"),
                    () => Lang.Pick(
                        $"Hạn trả {Lang.Date(date)}, đang nợ {PushMoney.Format(owed, wallet.Currency)}.",
                        $"Due {Lang.Date(date)}, you owe {PushMoney.Format(owed, wallet.Currency)}."),
                    new Dictionary<string, string> { ["type"] = "credit_due", ["relatedId"] = wallet.Id.ToString() },
                    cancellationToken);
            }, "thẻ tín dụng");
        }
    }

    private const int EarliestHour = 8;

    public async Task NotifyBudgetAlertsAsync(DateTime since, CancellationToken cancellationToken = default)
    {
        foreach (var customerId in await _transactionRepository.GetOwnersWithChangesSinceAsync(since))
        {
            cancellationToken.ThrowIfCancellationRequested();
            await ContinueOnErrorAsync(() => NotifyBudgetsAsync(customerId, cancellationToken), "ngân sách");
        }
    }

    private async Task NotifyBudgetsAsync(Guid customerId, CancellationToken cancellationToken)
    {
        var zone = DayZone.Of(await _customerRepository.GetTimeZoneAsync(customerId));
        var today = zone.Today(DateTime.UtcNow).ToDateTime(TimeOnly.MinValue, DateTimeKind.Utc);

        // Chỉ kỳ đang diễn ra: sửa một khoản của tháng trước thì không còn gì để cảnh báo.
        var budgets = (await _budgetRepository.GetActiveForDateAsync(customerId, today))
            .Where(b => b.IsActive)
            .ToList();
        if (budgets.Count == 0) return;

        var spentByBudget = await _transactionRepository.GetSpentAmountsAsync(budgets, zone);

        foreach (var budget in budgets)
        {
            var spent = spentByBudget.GetValueOrDefault(budget.Id);
            var level = budget.AlertLevelFor(spent);
            var alerted = budget.AlertedLevel;
            if (level == alerted) continue;

            // Đánh dấu trước rồi mới gửi: hỏng giữa chừng thì mất một cảnh báo, còn hơn mỗi
            // phút báo lại một lần. Mức tụt xuống (xoá bớt khoản chi) cũng ghi lại, để lần
            // chạm sau còn báo.
            if (!await _budgetRepository.TrySetAlertedLevelAsync(budget.Id, alerted, level)) continue;
            if (level < alerted) continue;

            await SendToCustomerAsync(
                customerId,
                () => BudgetAlertMessage.Title(budget),
                () => BudgetAlertMessage.Body(budget, spent),
                new Dictionary<string, string> { ["type"] = "budget", ["relatedId"] = budget.Id.ToString() },
                cancellationToken);
        }
    }

    /// <summary>Một ví hay một người hỏng không được kéo theo những người còn lại trong lượt này.</summary>
    private async Task ContinueOnErrorAsync(Func<Task> notify, string subject)
    {
        try
        {
            await notify();
        }
        catch (Exception ex) when (ex is not OperationCanceledException)
        {
            _logger.LogError(ex, "Không báo được một thay đổi ở {Subject}.", subject);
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
                () => wallet.Name,
                () => Lang.Pick(
                    $"{share.Customer?.FullName ?? share.InvitedEmail} đã đồng ý dùng chung ví",
                    $"{share.Customer?.FullName ?? share.InvitedEmail} accepted your wallet invitation"),
                WalletData(wallet.Id),
                cancellationToken);
            return;
        }

        // Chưa xác minh thì chưa chắc người này giữ hộp thư được mời, không được cho biết gì.
        var invited = await _customerRepository.GetVerifiedByEmailAsync(share.InvitedEmail);
        if (invited is null) return;

        await SendToCustomerAsync(
            invited.Id,
            () => Lang.Pick("Lời mời dùng chung ví", "Shared wallet invitation"),
            () => Lang.Pick(
                $"{wallet.Customer?.FullName} mời bạn dùng chung ví {wallet.Name}",
                $"{wallet.Customer?.FullName} invited you to share the wallet {wallet.Name}"),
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
        if (Body() is null) return;

        var recipients = members.Select(s => s.CustomerId!.Value).Append(wallet.CustomerId)
            .Where(id => id != actorId)
            .Distinct();

        foreach (var recipient in recipients)
            await SendToCustomerAsync(recipient, () => wallet.Name, () => Body()!, WalletData(walletId), cancellationToken);

        string? Body() => WalletActivityMessage.Build(
            names.GetValueOrDefault(actorId, TransactionCreators.DeletedAccountName), wallet.Currency, activities);
    }

    /// <summary>Báo các máy khác của chính người vừa ghi, để máy đang mở kéo dữ liệu về ngay.</summary>
    private async Task NotifyOwnDevicesAsync(
        Guid customerId, string deviceId, IEnumerable<WalletActivity> activities, CancellationToken cancellationToken)
    {
        var devices = (await _deviceRepository.GetActiveByCustomerIdAsync(customerId)).ToList();
        var others = devices.Where(d => d.DeviceId != deviceId).ToList();
        if (others.Count == 0) return;

        // Người ghi thấy cả hai ví, nên hai vế là một lần chuyển, không phải một khoản thu hay chi.
        var changes = activities.Select(a => a.IsTransfer ? a with { SignedAmount = null } : a).ToList();
        var wallet = await _walletRepository.GetByIdAsync(changes[^1].WalletId);
        if (wallet is null) return;

        if (Body() is null) return;

        var name = devices.FirstOrDefault(d => d.DeviceId == deviceId)?.DeviceName;

        await SendToDevicesAsync(
            customerId,
            others,
            () => string.IsNullOrWhiteSpace(name)
                ? Lang.Pick("Cập nhật từ máy khác", "Updated from another device")
                : Lang.Pick($"Cập nhật từ {name}", $"Updated from {name}"),
            () => Body()!,
            new Dictionary<string, string> { ["type"] = "own_activity" },
            cancellationToken);

        string? Body() => WalletActivityMessage.Build(Lang.Pick("Bạn", "You"), wallet.Currency, changes);
    }

    private static Dictionary<string, string> WalletData(Guid walletId) =>
        new() { ["type"] = "shared_wallet", ["relatedId"] = walletId.ToString() };

    private async Task SendToCustomerAsync(
        Guid customerId,
        Func<string> title,
        Func<string> body,
        IDictionary<string, string> data,
        CancellationToken cancellationToken)
        => await SendToDevicesAsync(
            customerId,
            await _deviceRepository.GetActiveByCustomerIdAsync(customerId),
            title, body, data, cancellationToken);

    /// <param name="title">Hàm chứ không phải chữ: gọi tới mới biết người nhận đọc tiếng gì.</param>
    private async Task SendToDevicesAsync(
        Guid customerId,
        IEnumerable<CustomerDevice> devices,
        Func<string> title,
        Func<string> body,
        IDictionary<string, string> data,
        CancellationToken cancellationToken)
    {
        // Việc chính mình vừa làm ở máy khác: không phải tin mới nên coi như đã đọc, và không máy nào được báo thì
        // khỏi lưu, kẻo danh sách toàn những khoản tự mình ghi.
        var isOwnActivity = data["type"] == "own_activity";

        using var language = Lang.Use(await _customerRepository.GetLanguageAsync(customerId));
        var notification = new AppNotification
        {
            CustomerId = customerId,
            Type = data["type"],
            RelatedId = data.TryGetValue("relatedId", out var relatedId) ? relatedId : null,
            Title = title(),
            Body = body(),
            ReadAt = isOwnActivity ? DateTime.UtcNow : null,
        };
        var tokens = devices
            .Where(d => !string.IsNullOrWhiteSpace(d.FcmToken))
            .Select(d => d.FcmToken!)
            .ToList();

        // Lưu trước khi gửi: app nhận push là hỏi lại danh sách ngay.
        if (!isOwnActivity || tokens.Count > 0) await _notifications.AddAsync(notification);

        if (tokens.Count == 0)
        {
            _logger.LogDebug(
                "Bỏ qua gửi push cho khách hàng {CustomerId}: không có thiết bị nào đăng ký nhận.", customerId);
            return;
        }

        await _pushNotificationService.SendToDeviceTokensAsync(
            tokens, notification.Title, notification.Body, data, cancellationToken);
    }
}
