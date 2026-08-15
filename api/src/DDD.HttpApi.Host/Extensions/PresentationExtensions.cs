using Microsoft.AspNetCore.Cors;
using Microsoft.AspNetCore.SignalR;
using DDD.HttpApi.Host.Hubs;
using DDD.HttpApi.Host.Services;
using DDD.Application.Contracts.Notification;
using StackExchange.Redis;

namespace DDD.HttpApi.Host.Extensions;

public static class PresentationExtensions
{
    public static IServiceCollection AddPresentation(this IServiceCollection services, IConfiguration configuration)
    {
        services.AddControllers();

        // CORS
        services.AddCors(options =>
        {
            options.AddDefaultPolicy(policy =>
            {
                policy
                    .AllowAnyOrigin()
                    .AllowAnyMethod()
                    .AllowAnyHeader()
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