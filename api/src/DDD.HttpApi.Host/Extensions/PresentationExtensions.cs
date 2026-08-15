using Microsoft.AspNetCore.Cors;
using Microsoft.AspNetCore.SignalR;
using DDD.HttpApi.Host.Filters;
using DDD.HttpApi.Host.Hubs;
using DDD.HttpApi.Host.Services;
using DDD.Application.Contracts.Notification;
using StackExchange.Redis;

namespace DDD.HttpApi.Host.Extensions;

public static class PresentationExtensions
{
    public static IServiceCollection AddPresentation(this IServiceCollection services, IConfiguration configuration)
    {
        services.AddControllers(options =>
        {
            // Every response goes out in the { success, data, error, meta } envelope
            options.Filters.Add<ApiResponseWrapperFilter>();
        });

        // CORS — origins come from configuration; credentials require an explicit origin list,
        // so AllowAnyOrigin is never used here.
        var allowedOrigins = configuration.GetSection("Cors:AllowedOrigins").Get<string[]>()
            ?? throw new InvalidOperationException("Cors:AllowedOrigins is not configured.");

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
            });
        });

        // SignalR notification service (concrete SignalR implementation)
        services.AddScoped<INotificationService, SignalRNotificationService>();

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
}