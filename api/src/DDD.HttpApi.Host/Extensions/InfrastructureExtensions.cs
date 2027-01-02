using System.Text;
using DDD.Abstractions.Infrastructure;
using DDD.Abstractions;
using DDD.Auth;
using DDD.HttpApi.Host.Auth;
using DDD.Infrastructure.Auth;
using DDD.Infrastructure.Services;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Authorization;
using Microsoft.IdentityModel.Tokens;

namespace DDD.HttpApi.Host.Extensions;

public static class InfrastructureExtensions
{
    public static IServiceCollection AddInfrastructure(
        this IServiceCollection services, IConfiguration configuration, IHostEnvironment environment)
    {
        // JWT Configuration
        var jwtSecret = configuration["JWT:Secret"];
        if (string.IsNullOrWhiteSpace(jwtSecret))
        {
            throw new InvalidOperationException(
                "JWT:Secret is not configured. Đặt qua biến môi trường JWT__Secret, hoặc chạy ở " +
                "Development để dùng appsettings.Development.json.");
        }
        
        if (jwtSecret.Length < 32)
        {
            throw new InvalidOperationException("JWT:Secret must be at least 32 characters.");
        }

        var jwtIssuer = configuration["JWT:Issuer"] ?? "SupperApp";
        var jwtAudience = configuration["JWT:Audience"] ?? "SupperApp";

        var authOptions = new AuthOptions();
        configuration.GetSection(AuthOptions.SectionName).Bind(authOptions);
        services.AddSingleton(authOptions);

        var jwtExpirationMinutes = authOptions.AccessTokenLifetimeMinutes;

        services.AddAuthentication(options =>
        {
            options.DefaultAuthenticateScheme = JwtBearerDefaults.AuthenticationScheme;
            options.DefaultChallengeScheme = JwtBearerDefaults.AuthenticationScheme;
        })
        .AddJwtBearer(options =>
        {
            options.TokenValidationParameters = new TokenValidationParameters
            {
                ValidateIssuerSigningKey = true,
                IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtSecret)),
                ValidateIssuer = true,
                ValidIssuer = jwtIssuer,
                ValidateAudience = true,
                ValidAudience = jwtAudience,
                ValidateLifetime = true,
                ClockSkew = TimeSpan.Zero
            };
            // Allow SignalR to pass JWT via query string when headers are not available.
            options.Events = new JwtBearerEvents
            {
                OnMessageReceived = context =>
                {
                    var accessToken = context.Request.Query["access_token"];
                    var path = context.HttpContext.Request.Path;
                    if (!string.IsNullOrEmpty(accessToken) && path.StartsWithSegments("/hubs/notification"))
                    {
                        context.Token = accessToken;
                    }
                    return Task.CompletedTask;
                }
            };
        });

        // Every endpoint requires an authenticated caller unless it opts out with [AllowAnonymous].
        services.AddAuthorization(options =>
        {
            options.FallbackPolicy = new AuthorizationPolicyBuilder()
                .RequireAuthenticatedUser()
                .Build();

            // Hub SignalR cho admin: chỉ cần là admin (CustomerId == null), không quan tâm
            // tên role vì role Custom có thể đặt tên bất kỳ (vd. "Support", "Manager").
            options.AddPolicy("RequireAdmin", policy =>
                policy.RequireAssertion(ctx =>
                    ctx.User?.Identity?.IsAuthenticated == true &&
                    ctx.User.FindFirst("CustomerId") is null));
        });

        // Caller identity resolved from the JWT of the current request
        services.AddHttpContextAccessor();
        services.AddScoped<ICurrentUser, CurrentUser>();

        // Infrastructure Services
        services.AddSingleton<IJwtService>(sp => new JwtService(jwtSecret, jwtIssuer, jwtAudience, jwtExpirationMinutes));
        services.AddSingleton<IPasswordHasher, PasswordHasher>();
        
        var emailOptions = new EmailOptions();
        configuration.GetSection(EmailOptions.SectionName).Bind(emailOptions);

        if (environment.IsProduction())
        {
            var mailErrors = MailSettingsValidator.Validate(
                emailOptions, configuration["JWT:ResetPasswordUrl"], configuration["JWT:CustomerResetPasswordUrl"]);
            if (mailErrors.Count > 0)
                throw new InvalidOperationException(
                    "Chưa cấu hình xong phần gửi mail (xem api/README.md):\n- " + string.Join("\n- ", mailErrors));
        }

        services.AddSingleton(emailOptions);
        services.AddSingleton<IEmailService, EmailService>();

        var storageOptions = new StorageOptions();
        configuration.GetSection(StorageOptions.SectionName).Bind(storageOptions);

        if (string.IsNullOrWhiteSpace(storageOptions.PhotoPath))
            throw new InvalidOperationException(
                "Chưa cấu hình Storage:PhotoPath, thư mục giữ ảnh đính kèm (xem api/README.md).");

        storageOptions.PhotoPath = Path.Combine(environment.ContentRootPath, storageOptions.PhotoPath);
        services.AddSingleton(storageOptions);
        services.AddSingleton<IPhotoStorage, LocalPhotoStorage>();

        var firebaseOptions = new FirebaseOptions();
        configuration.GetSection(FirebaseOptions.SectionName).Bind(firebaseOptions);
        services.AddSingleton(firebaseOptions);
        services.AddSingleton<IPushNotificationService, FirebasePushNotificationService>();

        var googleAuthOptions = new GoogleAuthOptions();
        configuration.GetSection(GoogleAuthOptions.SectionName).Bind(googleAuthOptions);
        services.AddSingleton(googleAuthOptions);
        services.AddSingleton<IGoogleAuthVerifier, GoogleAuthVerifier>();

        var googlePlayOptions = new GooglePlayOptions();
        configuration.GetSection(GooglePlayOptions.SectionName).Bind(googlePlayOptions);
        services.AddSingleton(googlePlayOptions);
        if (googlePlayOptions.FakeStore)
        {
            if (!environment.IsDevelopment())
                throw new InvalidOperationException("GooglePlay:FakeStore chỉ được bật ở Development.");
            services.AddSingleton<IGooglePlayClient, FakeGooglePlayClient>();
        }
        else services.AddHttpClient<IGooglePlayClient, GooglePlayClient>(client =>
        {
            client.BaseAddress = new Uri("https://androidpublisher.googleapis.com/");
            client.Timeout = TimeSpan.FromSeconds(15);
        })
        // Mã mua hàng nằm trong địa chỉ, không để lọt vào log.
        .RemoveAllLoggers();

        var aiOptions = new AiOptions();
        configuration.GetSection(AiOptions.SectionName).Bind(aiOptions);
        services.AddSingleton(aiOptions);
        services.AddSingleton<IAiClient, ClaudeClient>();

        // Tỉ giá quy đổi: open.er-api.com miễn phí, không cần key. Cache nằm trong
        // ExchangeRateProvider vì nguồn chỉ cập nhật khoảng 1 lần/ngày.
        services.AddMemoryCache();
        services.AddHttpClient<ICurrencyRateProvider, ExchangeRateProvider>(client =>
        {
            client.BaseAddress = new Uri("https://open.er-api.com/");
            client.Timeout = TimeSpan.FromSeconds(10);
        });

        return services;
    }
}
