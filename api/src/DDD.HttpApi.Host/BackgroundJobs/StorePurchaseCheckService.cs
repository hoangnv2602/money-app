using DDD.Subscriptions;

namespace DDD.HttpApi.Host.BackgroundJobs;

/// <summary>Hỏi lại cửa hàng về các gói tới hạn: đã gia hạn, bị huỷ hay hoàn tiền.</summary>
public class StorePurchaseCheckService : BackgroundService
{
    private static readonly TimeSpan Interval = TimeSpan.FromMinutes(1);

    private readonly IServiceScopeFactory _scopeFactory;
    private readonly ILogger<StorePurchaseCheckService> _logger;

    public StorePurchaseCheckService(IServiceScopeFactory scopeFactory, ILogger<StorePurchaseCheckService> logger)
    {
        _scopeFactory = scopeFactory;
        _logger = logger;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        using var timer = new PeriodicTimer(Interval);
        while (await timer.WaitForNextTickAsync(stoppingToken))
        {
            try
            {
                using var scope = _scopeFactory.CreateScope();
                await scope.ServiceProvider.GetRequiredService<IStorePurchaseService>()
                    .RecheckDueInternalAsync(stoppingToken);
            }
            catch (Exception ex) when (ex is not OperationCanceledException)
            {
                _logger.LogError(ex, "Lỗi khi kiểm lại gói mua ở cửa hàng.");
            }
        }
    }
}
