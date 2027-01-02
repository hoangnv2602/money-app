using DDD.Abstractions.Infrastructure;
using DDD.Customers;
using DDD.Exceptions;
using DDD.Localization;
using DDD.Payments;
using Microsoft.Extensions.Logging;

namespace DDD.Subscriptions;

/// <summary>
/// Gói mua qua Google Play. Google tự gia hạn, huỷ và hoàn tiền mà không hỏi server, nên ngoài lúc mua còn phải
/// hỏi lại đều đặn: mỗi ngày một lần, và ngay khi kỳ đã trả vừa hết.
/// </summary>
public class StorePurchaseService : IStorePurchaseService
{
    private const int BatchSize = 50;
    private static readonly TimeSpan RoutineCheck = TimeSpan.FromDays(1);
    private static readonly TimeSpan RecoverCheck = TimeSpan.FromHours(1);
    private static readonly TimeSpan RetryCheck = TimeSpan.FromMinutes(5);

    private readonly IStorePurchaseRepository _purchases;
    private readonly ISubscriptionPlanRepository _plans;
    private readonly ICustomerRepository _customers;
    private readonly IGooglePlayClient _google;
    private readonly GooglePlayOptions _options;
    private readonly ILogger<StorePurchaseService> _logger;

    public StorePurchaseService(
        IStorePurchaseRepository purchases,
        ISubscriptionPlanRepository plans,
        ICustomerRepository customers,
        IGooglePlayClient google,
        GooglePlayOptions options,
        ILogger<StorePurchaseService> logger)
    {
        _purchases = purchases;
        _plans = plans;
        _customers = customers;
        _google = google;
        _options = options;
        _logger = logger;
    }

    public async Task<SubscriptionDto?> RegisterGooglePlayAsync(Guid customerId, GooglePlayPurchaseRequest request)
    {
        if (!_options.IsConfigured)
            throw new ServiceUnavailableException(Lang.Pick(
                "Hiện chưa mua được gói trong app.", "In-app purchases aren't available yet."));

        var token = request.PurchaseToken.Trim();
        var google = token.Length is 0 or > 1000 ? null : await _google.GetSubscriptionAsync(token);
        if (google is null)
            throw new ArgumentException(Lang.Pick(
                "Google Play không tìm thấy lần mua này.", "Google Play couldn't find this purchase."));

        var purchase = await _purchases.GetByTokenAsync(token);
        if (purchase is null ? await IsForAnotherAccountAsync(google, customerId) : purchase.CustomerId != customerId)
            throw new InvalidOperationException(Lang.Pick(
                "Gói này đã được mua cho một tài khoản khác. Hãy đăng nhập đúng tài khoản đó để dùng.",
                "This plan was bought for another account. Sign in to that account to use it."));

        purchase ??= new StorePurchase { CustomerId = customerId, PurchaseToken = token };
        await ApplyAsync(purchase, google, DateTime.UtcNow);

        return purchase.Subscription is { Status: "Active" } period ? SubscriptionService.MapSubscriptionToDto(period) : null;
    }

    public async Task<int> RecheckDueInternalAsync(CancellationToken cancellationToken = default)
    {
        if (!_options.IsConfigured) return 0;

        var due = await _purchases.GetDueAsync(DateTime.UtcNow, BatchSize, cancellationToken);
        foreach (var purchase in due)
        {
            cancellationToken.ThrowIfCancellationRequested();
            try
            {
                if (await _google.GetSubscriptionAsync(purchase.PurchaseToken, cancellationToken) is { } google)
                    await ApplyAsync(purchase, google, DateTime.UtcNow);
                else if (purchase.ExpiresAt > DateTime.UtcNow)
                    // Gói còn hạn mà Google bảo không có thì nhiều khả năng cấu hình sai, đừng cắt gói của người đã trả tiền.
                    await PostponeAsync(purchase, "Google Play không nhận ra gói còn hạn {PurchaseId}.");
                else
                    await EndAsync(purchase, DateTime.UtcNow);
            }
            catch (Exception ex) when (ex is not OperationCanceledException)
            {
                // Một lần mua hỏng không được chặn các lần khác, và cũng không được hỏi dồn dập.
                await PostponeAsync(purchase, "Không kiểm được gói Google Play {PurchaseId}.", ex);
            }
        }
        return due.Count;
    }

    private async Task PostponeAsync(StorePurchase purchase, string reason, Exception? error = null)
    {
        _logger.LogError(error, reason, purchase.Id);
        purchase.NextCheckAt = DateTime.UtcNow + RetryCheck;
        await _purchases.SaveAsync(purchase);
    }

    /// <summary>Xoá tài khoản rồi đăng ký lại thì vẫn dùng tiếp được gói Google đang thu tiền.</summary>
    private async Task<bool> IsForAnotherAccountAsync(GooglePlayPurchase google, Guid customerId) =>
        Guid.TryParse(google.AccountId, out var owner) && owner != customerId &&
        await _customers.GetByIdAsync(owner) is not null;

    private async Task ApplyAsync(StorePurchase purchase, GooglePlayPurchase google, DateTime now)
    {
        var usable = GooglePlayStates.AllowsUse(google.State) && google.ExpiresAt > now;
        purchase.ProductId = google.ProductId;
        purchase.State = google.State;
        purchase.ExpiresAt = google.ExpiresAt;
        purchase.UpdatedAt = now;

        if (usable)
        {
            await OpenPeriodAsync(purchase, google, now);
            var afterExpiry = google.ExpiresAt!.Value.AddMinutes(1);
            purchase.NextCheckAt = afterExpiry < now + RoutineCheck ? afterExpiry : now + RoutineCheck;
        }
        else
        {
            ClosePeriod(purchase, now);
            purchase.NextCheckAt =
                GooglePlayStates.MayRecover(google.State) ? now + RecoverCheck
                // Vừa hết kỳ mà Google chưa kịp ghi lần gia hạn.
                : GooglePlayStates.AllowsUse(google.State) ? now + RetryCheck
                : null;
        }

        // Đổi gói hay đăng ký lại thì mã cũ hết vai trò, để nguyên là một người có hai gói.
        if (usable && google.LinkedPurchaseToken is { } oldToken && oldToken != purchase.PurchaseToken &&
            await _purchases.GetByTokenAsync(oldToken) is { } old)
            await EndAsync(old, now);

        await _purchases.SaveAsync(purchase);

        if (usable && google.NeedsAcknowledgement) await AcknowledgeAsync(purchase, now);
    }

    private async Task OpenPeriodAsync(StorePurchase purchase, GooglePlayPurchase google, DateTime now)
    {
        var plan = await _plans.GetByGooglePlayProductIdAsync(google.ProductId) ?? purchase.Subscription?.SubscriptionPlan
            ?? throw new InvalidOperationException(Lang.Pick(
                "Gói này hiện không bán.", "This plan isn't for sale right now."));

        var current = purchase.Subscription;
        if (current is null || (google.OrderId is not null && current.PaymentId != google.OrderId))
        {
            ClosePeriod(purchase, now);
            current = new Subscription
            {
                CustomerId = purchase.CustomerId,
                StartDate = now,
                // Tiền khách trả theo nước của họ do Google giữ; ở đây ghi giá niêm yết, mua thử thì 0.
                Amount = google.IsTest ? 0 : plan.DiscountedPrice ?? plan.Price,
                PaymentMethod = PaymentMethods.GooglePlay,
                PaymentId = google.OrderId
            };
            purchase.Subscription = current;
            purchase.SubscriptionId = current.Id;
        }

        current.SubscriptionPlanId = plan.Id;
        current.SubscriptionPlan = plan;
        current.EndDate = google.ExpiresAt!.Value;
        current.Status = "Active";
        current.UpdatedAt = now;
    }

    private static void ClosePeriod(StorePurchase purchase, DateTime now)
    {
        if (purchase.Subscription is not { Status: "Active" } period) return;
        period.Status = "Expired";
        if (period.EndDate > now) period.EndDate = now;
        period.UpdatedAt = now;
    }

    private async Task EndAsync(StorePurchase purchase, DateTime now)
    {
        ClosePeriod(purchase, now);
        purchase.State = GooglePlayStates.Expired;
        purchase.NextCheckAt = null;
        purchase.UpdatedAt = now;
        await _purchases.SaveAsync(purchase);
    }

    private async Task AcknowledgeAsync(StorePurchase purchase, DateTime now)
    {
        try
        {
            await _google.AcknowledgeAsync(purchase.ProductId, purchase.PurchaseToken);
        }
        catch (ServiceUnavailableException ex)
        {
            // Gói đã mở rồi, khách không cần biết; lần kiểm sau báo lại.
            _logger.LogWarning(ex, "Chưa báo được cho Google là đã giao gói {PurchaseId}.", purchase.Id);
            purchase.NextCheckAt = now + RetryCheck;
            await _purchases.SaveAsync(purchase);
        }
    }
}
