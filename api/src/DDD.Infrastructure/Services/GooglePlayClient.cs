using System.Net;
using System.Net.Http.Headers;
using System.Text.Json;
using DDD.Abstractions.Infrastructure;
using DDD.Exceptions;
using DDD.Localization;
using Google.Apis.Auth.OAuth2;
using Microsoft.Extensions.DependencyInjection;

namespace DDD.Infrastructure.Services;

public class GooglePlayClient : IGooglePlayClient
{
    private const string Scope = "https://www.googleapis.com/auth/androidpublisher";

    private readonly HttpClient _http;
    private readonly string _packageName;
    private readonly Func<CancellationToken, Task<string>> _accessToken;

    /// <summary>Phải đánh dấu: có hai hàm dựng cùng nhận HttpClient thì DI không tự chọn được.</summary>
    [ActivatorUtilitiesConstructor]
    public GooglePlayClient(HttpClient http, GooglePlayOptions options)
        : this(http, options, TokenSource(options))
    {
    }

    /// <summary>Test thay phần xin token, vì phần đó gọi thẳng ra Google.</summary>
    public GooglePlayClient(HttpClient http, GooglePlayOptions options, Func<CancellationToken, Task<string>> accessToken)
    {
        _http = http;
        _packageName = options.PackageName;
        _accessToken = accessToken;
    }

    public async Task<GooglePlayPurchase?> GetSubscriptionAsync(
        string purchaseToken, CancellationToken cancellationToken = default)
    {
        using var response = await SendAsync(
            HttpMethod.Get, $"purchases/subscriptionsv2/tokens/{Uri.EscapeDataString(purchaseToken)}", cancellationToken);

        // Mã bịa, mã của app khác, hoặc gói hết hạn quá 60 ngày.
        if (response.StatusCode is HttpStatusCode.BadRequest or HttpStatusCode.NotFound or HttpStatusCode.Gone) return null;
        EnsureSuccess(response);

        await using var body = await response.Content.ReadAsStreamAsync(cancellationToken);
        using var json = await JsonDocument.ParseAsync(body, cancellationToken: cancellationToken);
        return Parse(json.RootElement);
    }

    public async Task AcknowledgeAsync(
        string productId, string purchaseToken, CancellationToken cancellationToken = default)
    {
        using var response = await SendAsync(
            HttpMethod.Post,
            $"purchases/subscriptions/{Uri.EscapeDataString(productId)}/tokens/{Uri.EscapeDataString(purchaseToken)}:acknowledge",
            cancellationToken);
        EnsureSuccess(response);
    }

    private async Task<HttpResponseMessage> SendAsync(HttpMethod method, string path, CancellationToken cancellationToken)
    {
        try
        {
            using var request = new HttpRequestMessage(
                method, $"androidpublisher/v3/applications/{Uri.EscapeDataString(_packageName)}/{path}");
            request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", await _accessToken(cancellationToken));
            if (method == HttpMethod.Post)
                request.Content = new StringContent("{}", System.Text.Encoding.UTF8, "application/json");
            return await _http.SendAsync(request, cancellationToken);
        }
        catch (Exception ex) when (!cancellationToken.IsCancellationRequested)
        {
            // Gồm cả lỗi xin token: khoá sai hay bị thu hồi thì với người dùng cũng là chưa hỏi được Google.
            throw Unavailable(ex);
        }
    }

    private static void EnsureSuccess(HttpResponseMessage response)
    {
        if (!response.IsSuccessStatusCode)
            throw Unavailable(new HttpRequestException($"Google Play trả {(int)response.StatusCode}."));
    }

    private static ServiceUnavailableException Unavailable(Exception inner) => new(Lang.Pick(
        "Chưa kiểm tra được với Google Play. Nếu bạn đã trả tiền, gói sẽ tự mở khi kết nối lại được.",
        "We couldn't check with Google Play. If you've already paid, your plan will open once the connection is back."), inner);

    private static GooglePlayPurchase? Parse(JsonElement root)
    {
        if (!root.TryGetProperty("lineItems", out var items) || items.GetArrayLength() == 0) return null;

        // Đang đổi gói thì có hai dòng; dòng còn hạn lâu hơn là dòng đang dùng.
        var item = items.EnumerateArray().OrderByDescending(i => Time(i, "expiryTime") ?? DateTime.MinValue).First();
        var account = root.TryGetProperty("externalAccountIdentifiers", out var ids)
            ? Text(ids, "obfuscatedExternalAccountId")
            : null;

        return new GooglePlayPurchase
        {
            State = Text(root, "subscriptionState") ?? "SUBSCRIPTION_STATE_UNSPECIFIED",
            ProductId = Text(item, "productId") ?? string.Empty,
            ExpiresAt = Time(item, "expiryTime"),
            OrderId = Text(item, "latestSuccessfulOrderId"),
            NeedsAcknowledgement = Text(root, "acknowledgementState") == "ACKNOWLEDGEMENT_STATE_PENDING",
            LinkedPurchaseToken = Text(root, "linkedPurchaseToken"),
            AccountId = account,
            IsTest = root.TryGetProperty("testPurchase", out _)
        };
    }

    private static string? Text(JsonElement element, string name) =>
        element.TryGetProperty(name, out var value) ? value.GetString() : null;

    private static DateTime? Time(JsonElement element, string name) =>
        element.TryGetProperty(name, out var value) ? value.GetDateTimeOffset().UtcDateTime : null;

    private static Func<CancellationToken, Task<string>> TokenSource(GooglePlayOptions options)
    {
        var credential = new Lazy<ITokenAccess>(() =>
            GoogleCredential.FromJson(options.ServiceAccountJson).CreateScoped(Scope));
        return cancellationToken => credential.Value.GetAccessTokenForRequestAsync(cancellationToken: cancellationToken);
    }
}
