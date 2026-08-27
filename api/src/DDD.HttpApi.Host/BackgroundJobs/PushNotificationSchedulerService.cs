using DDD.Notifications;

namespace DDD.HttpApi.Host.BackgroundJobs;

/// <summary>
/// Quét Reminder đến hạn và RecurringRule sắp chạy mỗi phút, gửi push qua
/// <see cref="IPushDispatchService"/>. Đây là <see cref="BackgroundService"/> chuẩn của
/// .NET chứ không phải Hangfire/Quartz — dự án chưa cài scheduler nào, và với tần suất
/// mỗi phút thì PeriodicTimer là đủ, không cần thêm phụ thuộc.
/// </summary>
public class PushNotificationSchedulerService : BackgroundService
{
    private static readonly TimeSpan Interval = TimeSpan.FromMinutes(1);

    private readonly IServiceScopeFactory _scopeFactory;
    private readonly ILogger<PushNotificationSchedulerService> _logger;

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
    }
}
