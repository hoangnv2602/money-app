using DDD.Abstractions.Infrastructure;
using FirebaseAdmin;
using FirebaseAdmin.Messaging;
using Google.Apis.Auth.OAuth2;
using Microsoft.Extensions.Logging;

namespace DDD.Infrastructure.Services;

/// <summary>
/// Gửi push qua Firebase Cloud Messaging bằng Firebase Admin SDK. Ở máy dev chưa cấu hình
/// service-account thì im lặng bỏ qua (chỉ log cảnh báo) thay vì làm sập luồng nghiệp vụ gọi vào.
/// </summary>
public class FirebasePushNotificationService : IPushNotificationService
{
    private readonly ILogger<FirebasePushNotificationService> _logger;
    private readonly Lazy<FirebaseApp?> _app;

    public FirebasePushNotificationService(FirebaseOptions options, ILogger<FirebasePushNotificationService> logger)
    {
        _logger = logger;
        _app = new Lazy<FirebaseApp?>(() => CreateApp(options));
    }

    public async Task SendToDeviceTokensAsync(
        IReadOnlyCollection<string> deviceTokens,
        string title,
        string body,
        IDictionary<string, string>? data = null,
        CancellationToken cancellationToken = default)
    {
        if (deviceTokens.Count == 0) return;

        var app = _app.Value;
        if (app is null)
        {
            _logger.LogWarning(
                "Bỏ qua gửi push \"{Title}\": chưa cấu hình Firebase:ServiceAccountJson.", title);
            return;
        }

        var message = new MulticastMessage
        {
            Tokens = deviceTokens.ToList(),
            Notification = new Notification { Title = title, Body = body },
            // Mức thường thì Android giữ lại tới khi máy thức, nhắc nhở tới muộn cả giờ.
            Android = new AndroidConfig { Priority = Priority.High },
            Data = data as IReadOnlyDictionary<string, string> ?? data?.ToDictionary(kv => kv.Key, kv => kv.Value)
        };

        try
        {
            var response = await FirebaseMessaging.GetMessaging(app)
                .SendEachForMulticastAsync(message, cancellationToken);

            if (response.FailureCount > 0)
            {
                _logger.LogWarning(
                    "Gửi push \"{Title}\" thất bại cho {FailureCount}/{Total} thiết bị.",
                    title, response.FailureCount, deviceTokens.Count);
            }
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Không gửi được push \"{Title}\".", title);
        }
    }

    public async Task SendSignalAsync(IReadOnlyCollection<string> deviceTokens, string type)
    {
        if (deviceTokens.Count == 0) return;

        try
        {
            if (_app.Value is not { } app) return;

            // Mức ưu tiên thường: Google hạ hạng app hay gửi tin khẩn mà không hiện gì, làm nhắc nhở thật tới muộn.
            await FirebaseMessaging.GetMessaging(app).SendEachForMulticastAsync(new MulticastMessage
            {
                Tokens = deviceTokens.ToList(),
                Data = new Dictionary<string, string> { ["type"] = type },
                Apns = new ApnsConfig { Aps = new Aps { ContentAvailable = true } }
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Không gửi được tín hiệu {Type}.", type);
        }
    }

    private static FirebaseApp? CreateApp(FirebaseOptions options)
    {
        if (string.IsNullOrWhiteSpace(options.ServiceAccountJson))
            return null;

        return FirebaseApp.Create(new AppOptions
        {
            Credential = GoogleCredential.FromJson(options.ServiceAccountJson)
        });
    }
}
