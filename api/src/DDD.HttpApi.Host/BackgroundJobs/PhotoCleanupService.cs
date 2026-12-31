using DDD.Transactions;

namespace DDD.HttpApi.Host.BackgroundJobs;

/// <summary>Mỗi ngày xoá ảnh của những giao dịch không còn nữa.</summary>
public class PhotoCleanupService : BackgroundService
{
    private static readonly TimeSpan Interval = TimeSpan.FromDays(1);

    /// <summary>Không chen vào lúc server đang khởi động.</summary>
    private static readonly TimeSpan FirstRun = TimeSpan.FromMinutes(10);

    private readonly IServiceScopeFactory _scopeFactory;
    private readonly ILogger<PhotoCleanupService> _logger;

    public PhotoCleanupService(IServiceScopeFactory scopeFactory, ILogger<PhotoCleanupService> logger)
    {
        _scopeFactory = scopeFactory;
        _logger = logger;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        await Task.Delay(FirstRun, stoppingToken);
        using var timer = new PeriodicTimer(Interval);

        do
        {
            try
            {
                using var scope = _scopeFactory.CreateScope();
                var photos = scope.ServiceProvider.GetRequiredService<ITransactionPhotoService>();
                var removed = await photos.RemoveOrphansInternalAsync(stoppingToken);
                if (removed > 0) _logger.LogInformation("Đã xoá {Count} ảnh của giao dịch không còn.", removed);
            }
            catch (Exception ex) when (ex is not OperationCanceledException)
            {
                _logger.LogError(ex, "Lỗi khi dọn ảnh đính kèm.");
            }
        } while (await timer.WaitForNextTickAsync(stoppingToken));
    }
}
