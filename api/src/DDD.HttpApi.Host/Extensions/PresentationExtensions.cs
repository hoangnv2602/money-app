using DDD.Auth;
using DDD.HttpApi.Host.BackgroundJobs;
using DDD.HttpApi.Host.Filters;
using DDD.HttpApi.Host.Hubs;
using DDD.HttpApi.Host.Services;
using DDD.Notifications;
using Microsoft.AspNetCore.Cors;
using Microsoft.AspNetCore.SignalR;
using StackExchange.Redis;

namespace DDD.HttpApi.Host.Extensions;

public static class PresentationExtensions
{
    public static IServiceCollection AddPresentation(
        this IServiceCollection services,
        IConfiguration configuration,
        IHostEnvironment environment)
    {
        services.AddScoped<PermissionAuthorizationFilter>();
        services.AddSingleton(new FailedLoginLimiter(TimeProvider.System));

        services.AddControllers(options =>
        {
            // Every response goes out in the { success, data, error, meta } envelope
            options.Filters.Add<ApiResponseWrapperFilter>();

            // Bảo vệ mọi endpoint có [RequirePermission]. Filter tự bỏ qua nếu
            // endpoint không gắn attribute nên không cần gắn riêng cho từng controller.
            options.Filters.AddService<PermissionAuthorizationFilter>();
            options.Filters.Add<FailedLoginFilter>();
        });

        // CORS — origins come from configuration; credentials require an explicit origin list,
        // so AllowAnyOrigin is never used here.
        var allowedOrigins = configuration.GetSection("Cors:AllowedOrigins").Get<string[]>()
            ?? throw new InvalidOperationException("Cors:AllowedOrigins is not configured.");

        var isDevelopment = environment.IsDevelopment();

        services.AddCors(options =>
        {
            options.AddDefaultPolicy(policy =>
            {
                policy
                    .WithOrigins(allowedOrigins)
                    .AllowAnyMethod()
                    .AllowAnyHeader()
                    .AllowCredentials()
                    .WithExposedHeaders("X-Pagination");

                if (isDevelopment)
                {
                    // Trên máy dev, mỗi client lại nghe một cổng khác nhau: `flutter run -d chrome`
                    // lấy cổng ngẫu nhiên mỗi lần chạy, Next.js nhảy sang 3001 khi 3000 bận.
                    // Không thể liệt kê hết nên chấp nhận mọi cổng của localhost — và CHỈ ở
                    // Development. Staging/production vẫn đi theo whitelist trong cấu hình.
                    policy.SetIsOriginAllowed(IsLocalhost);
                }
            });
        });

        // SignalR notification service (concrete SignalR implementation)
        services.AddScoped<INotificationService, SignalRNotificationService>();

        // Job nền gửi push cho Reminder đến hạn và RecurringRule sắp chạy
        services.AddHostedService<PushNotificationSchedulerService>();
        services.AddHostedService<PhotoCleanupService>();
        services.AddHostedService<StorePurchaseCheckService>();

        // SignalR Configuration
        var redisConnectionString = configuration.GetValue<string>("Redis:ConnectionString");


        if (!string.IsNullOrWhiteSpace(redisConnectionString))
        {
            // Production: Redis Backplane for horizontal scaling across multiple servers
            services.AddSignalR()
                .AddStackExchangeRedis(redisConnectionString, options =>
                {
                    var parsedOptions = ConfigurationOptions.Parse(redisConnectionString);
                    parsedOptions.AbortOnConnectFail = false;
                    options.Configuration = parsedOptions;
                    options.Configuration.ChannelPrefix = RedisChannel.Literal("NotificationHub");
                });
        }
        else
        {
            // Development: In-memory SignalR (single server only)
            services.AddSignalR();
        }

        return services;
    }

    public static void MapHubs(this WebApplication app)
    {
        app.MapHub<NotificationHub>("/hubs/notification");
    }
    /// <summary>
    /// Origin có trỏ về chính máy đang chạy hay không, bỏ qua cổng. Chỉ dùng cho
    /// Development — ở đây "tin cậy" đồng nghĩa với "cùng một máy lập trình viên".
    /// </summary>
    private static bool IsLocalhost(string origin)
    {
        if (!Uri.TryCreate(origin, UriKind.Absolute, out var uri))
            return false;

        if (uri.Scheme != Uri.UriSchemeHttp && uri.Scheme != Uri.UriSchemeHttps)
            return false;

        return uri.Host is "localhost" or "127.0.0.1" or "[::1]" or "::1";
    }

}
