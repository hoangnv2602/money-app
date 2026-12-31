using DDD.Budgets;
using DDD.Notifications;
using DDD.RecurringRules;

namespace DDD.HttpApi.Host.BackgroundJobs;

/// <summary>
/// Mỗi phút: sinh giao dịch cho RecurringRule đã đến hạn, sinh kỳ kế tiếp cho ngân sách
/// lặp lại đã hết kỳ, quét Reminder đến hạn và RecurringRule sắp chạy, và thay đổi ở ví dùng chung và ngân sách sắp hết, để gửi push qua
/// <see cref="IPushDispatchService"/>. Đây là
/// <see cref="BackgroundService"/> chuẩn của .NET chứ không phải Hangfire/Quartz — dự án
/// chưa cài scheduler nào, và với tần suất mỗi phút thì PeriodicTimer là đủ, không cần
/// thêm phụ thuộc.
/// </summary>
public class PushNotificationSchedulerService : BackgroundService
{
    private static readonly TimeSpan Interval = TimeSpan.FromMinutes(1);

    /// <summary>Giao dịch đóng dấu giờ trước khi ghi xong, nên lùi lại một chút để không sót.</summary>
    private static readonly TimeSpan BudgetCheckOverlap = TimeSpan.FromMinutes(1);

    private readonly IServiceScopeFactory _scopeFactory;
    private readonly ILogger<PushNotificationSchedulerService> _logger;

    /// <summary>Vừa khởi động thì xét lại một giờ, bù cho lúc server tắt để triển khai.</summary>
    private DateTime _budgetsCheckedAt = DateTime.UtcNow.AddHours(-1);

    public PushNotificationSchedulerService(
        IServiceScopeFactory scopeFactory,
        ILogger<PushNotificationSchedulerService> logger)
    {
        _scopeFactory = scopeFactory;
        _logger = logger;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        using var timer = new PeriodicTimer(Interval);

        do
        {
            await RunOnceAsync(stoppingToken);
        } while (await timer.WaitForNextTickAsync(stoppingToken));
    }

    private async Task RunOnceAsync(CancellationToken stoppingToken)
    {
        using var scope = _scopeFactory.CreateScope();
        var dispatchService = scope.ServiceProvider.GetRequiredService<IPushDispatchService>();
        var recurringRuleService = scope.ServiceProvider.GetRequiredService<IRecurringRuleService>();
        var budgetService = scope.ServiceProvider.GetRequiredService<IBudgetService>();

        try
        {
            // Đây là mắt xích thật sự sinh giao dịch — thiếu bước này thì quy tắc chỉ nằm
            // im trong bảng, số dư ví không bao giờ đổi dù đã "đến hạn".
            await recurringRuleService.ProcessDueRulesInternalAsync();
        }
        catch (Exception ex) when (ex is not OperationCanceledException)
        {
            _logger.LogError(ex, "Lỗi khi sinh giao dịch cho quy tắc định kỳ đến hạn.");
        }

        try
        {
            // Thiếu bước này thì ngân sách lặp lại chỉ sống đúng một kỳ rồi biến mất —
            // người dùng mở lại app ở tháng/tuần sau sẽ không thấy ngân sách đâu nữa.
            await budgetService.ProcessRecurringBudgetsInternalAsync();
        }
        catch (Exception ex) when (ex is not OperationCanceledException)
        {
            _logger.LogError(ex, "Lỗi khi sinh kỳ kế tiếp cho ngân sách lặp lại.");
        }

        try
        {
            await dispatchService.ProcessDueRemindersAsync(stoppingToken);
        }
        catch (Exception ex) when (ex is not OperationCanceledException)
        {
            _logger.LogError(ex, "Lỗi khi gửi push cho Reminder đến hạn.");
        }

        try
        {
            await dispatchService.NotifyUpcomingRecurringRulesAsync(stoppingToken);
        }
        catch (Exception ex) when (ex is not OperationCanceledException)
        {
            _logger.LogError(ex, "Lỗi khi gửi push cho giao dịch định kỳ sắp đến hạn.");
        }

        try
        {
            await dispatchService.NotifyWalletActivityAsync(stoppingToken);
        }
        catch (Exception ex) when (ex is not OperationCanceledException)
        {
            _logger.LogError(ex, "Lỗi khi gửi push cho thay đổi ở ví dùng chung.");
        }

        try
        {
            await dispatchService.NotifyCreditDueAsync(DateTime.UtcNow, stoppingToken);
        }
        catch (Exception ex) when (ex is not OperationCanceledException)
        {
            _logger.LogError(ex, "Lỗi khi gửi push hạn trả thẻ tín dụng.");
        }

        try
        {
            var startedAt = DateTime.UtcNow;
            await dispatchService.NotifyBudgetAlertsAsync(_budgetsCheckedAt - BudgetCheckOverlap, stoppingToken);
            _budgetsCheckedAt = startedAt;
        }
        catch (Exception ex) when (ex is not OperationCanceledException)
        {
            _logger.LogError(ex, "Lỗi khi gửi push cảnh báo ngân sách.");
        }
    }
}
