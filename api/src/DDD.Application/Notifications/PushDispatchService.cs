using DDD.Abstractions.Infrastructure;
using DDD.Devices;
using DDD.RecurringRules;
using DDD.Reminders;
using Microsoft.Extensions.Logging;

namespace DDD.Notifications;

public class PushDispatchService : IPushDispatchService
{
    private readonly IReminderRepository _reminderRepository;
    private readonly IRecurringRuleRepository _recurringRuleRepository;
    private readonly ICustomerDeviceRepository _deviceRepository;
    private readonly IPushNotificationService _pushNotificationService;
    private readonly ILogger<PushDispatchService> _logger;

    public PushDispatchService(
        IReminderRepository reminderRepository,
        IRecurringRuleRepository recurringRuleRepository,
        ICustomerDeviceRepository deviceRepository,
        IPushNotificationService pushNotificationService,
        ILogger<PushDispatchService> logger)
    {
        _reminderRepository = reminderRepository;
        _recurringRuleRepository = recurringRuleRepository;
        _deviceRepository = deviceRepository;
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
