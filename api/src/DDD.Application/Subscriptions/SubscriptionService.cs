using System.Text.RegularExpressions;
using DDD.Abstractions.Infrastructure;
using DDD.Common;
using DDD.Localization;
using DDD.Payments;

namespace DDD.Subscriptions;

public partial class SubscriptionService : ISubscriptionService
{
    private readonly ISubscriptionPlanRepository _planRepository;
    private readonly ISubscriptionRepository _subscriptionRepository;
    private readonly ResourceGuard _guard;
    private readonly GooglePlayOptions _googlePlay;

    public SubscriptionService(
        ISubscriptionPlanRepository planRepository,
        ISubscriptionRepository subscriptionRepository,
        ResourceGuard guard,
        GooglePlayOptions googlePlay)
    {
        _planRepository = planRepository;
        _subscriptionRepository = subscriptionRepository;
        _guard = guard;
        _googlePlay = googlePlay;
    }

    public async Task<List<SubscriptionPlanDto>> GetAllPlansAsync(string? category = null)
    {
        var plans = await _planRepository.GetAllAsync(category);
        return plans.Select(MapPlanToDto).ToList();
    }

    public async Task<List<SubscriptionPlanDto>> GetActivePlansAsync(string? category = null)
    {
        var plans = (await _planRepository.GetActiveAsync(category)).Select(MapPlanToDto).ToList();
        // Server chưa kiểm được hoá đơn mà app vẫn cho bấm mua thì khách mất tiền, gói không mở.
        if (!_googlePlay.IsConfigured) plans.ForEach(plan => plan.GooglePlayProductId = null);
        return plans;
    }

    public async Task<SubscriptionPlanDto?> GetPlanByIdAsync(Guid id)
    {
        var plan = await _planRepository.GetByIdAsync(id);
        return plan == null ? null : MapPlanToDto(plan);
    }

    public async Task<SubscriptionDto?> GetActiveSubscriptionAsync(
        Guid customerId, string category = SubscriptionPlanCategories.App)
    {
        _guard.EnsureCustomer(customerId);

        var subscription = await _subscriptionRepository.GetActiveByCustomerIdAsync(customerId, category);

        // Repository chỉ lọc theo Status; trạng thái không tự chuyển "Expired" theo thời
        // gian nên phải tự kiểm EndDate ở đây — cùng bẫy mà
        // CustomerDeviceService.ResolveMaxDevicesAsync đã gặp và tự xử lý riêng.
        if (subscription is null || subscription.EndDate < DateTime.UtcNow) return null;

        return MapSubscriptionToDto(subscription);
    }

    public async Task<SubscriptionPlanDto> CreatePlanAsync(CreateSubscriptionPlanRequest request)
    {
        _guard.EnsureAdmin();

        var plan = new SubscriptionPlan
        {
            Name = request.Name,
            Description = request.Description,
            PlanType = request.PlanType,
            Category = request.Category,
            Price = request.Price,
            DiscountedPrice = request.DiscountedPrice,
            DurationDays = request.DurationDays,
            IsActive = true,
            SortOrder = request.SortOrder,
            MaxDevices = request.MaxDevices,
            GooglePlayProductId = NullIfBlank(request.GooglePlayProductId)
        };

        EnsureSellable(plan);
        await EnsureOwnProductIdAsync(plan);
        await _planRepository.AddAsync(plan);
        return MapPlanToDto(plan);
    }

    public async Task<SubscriptionPlanDto> UpdatePlanAsync(Guid id, UpdateSubscriptionPlanRequest request)
    {
        _guard.EnsureAdmin();

        var plan = await _planRepository.GetByIdAsync(id);
        if (plan == null) throw new InvalidOperationException(Lang.Pick("Không tìm thấy gói đăng ký.", "Plan not found."));

        if (request.Name != null) plan.Name = request.Name;
        if (request.Description != null) plan.Description = request.Description;
        if (request.PlanType != null) plan.PlanType = request.PlanType;
        if (request.Category != null) plan.Category = request.Category;
        if (request.Price.HasValue) plan.Price = request.Price.Value;
        if (request.DiscountedPrice.HasValue) plan.DiscountedPrice = request.DiscountedPrice == 0 ? null : request.DiscountedPrice;
        if (request.DurationDays.HasValue) plan.DurationDays = request.DurationDays.Value;
        if (request.IsActive.HasValue) plan.IsActive = request.IsActive.Value;
        if (request.SortOrder.HasValue) plan.SortOrder = request.SortOrder.Value;
        if (request.MaxDevices.HasValue) plan.MaxDevices = request.MaxDevices.Value;
        if (request.GooglePlayProductId != null) plan.GooglePlayProductId = NullIfBlank(request.GooglePlayProductId);

        EnsureSellable(plan);
        await EnsureOwnProductIdAsync(plan);
        plan.UpdatedAt = DateTime.UtcNow;
        await _planRepository.UpdateAsync(plan);
        return MapPlanToDto(plan);
    }

    private static string? NullIfBlank(string? text) => string.IsNullOrWhiteSpace(text) ? null : text.Trim();

    /// <summary>Quy định đặt mã của Play Console.</summary>
    [GeneratedRegex("^[a-z0-9][a-z0-9_.]{0,39}$")]
    private static partial Regex ProductIdFormat();

    private async Task EnsureOwnProductIdAsync(SubscriptionPlan plan)
    {
        if (plan.GooglePlayProductId is not { } productId) return;
        if (!ProductIdFormat().IsMatch(productId))
            throw new ArgumentException(Lang.Pick(
                "Mã Google Play chỉ gồm chữ thường không dấu, số, dấu gạch dưới và dấu chấm, tối đa 40 ký tự.",
                "A Google Play product ID can only use lowercase letters, numbers, underscores and periods, up to 40 characters."));
        if (await _planRepository.GetByGooglePlayProductIdAsync(productId) is { } other && other.Id != plan.Id)
            throw new ArgumentException(Lang.Pick(
                $"Mã Google Play này đang dùng cho gói {other.Name}.",
                $"This Google Play product ID is already used by {other.Name}."));
    }

    private static void EnsureSellable(SubscriptionPlan plan)
    {
        if (plan.Price < 0) throw new ArgumentException(Lang.Pick("Giá gói không được âm.", "Plan price can't be negative."));
        // Khách trả theo giá khuyến mãi: để cao hơn giá gốc thì hạ giá gốc mà khách vẫn bị thu giá cũ.
        if (plan.DiscountedPrice is { } sale && (sale <= 0 || sale >= plan.Price))
            throw new ArgumentException(Lang.Pick(
                "Giá khuyến mãi phải lớn hơn 0 và thấp hơn giá gốc.",
                "The sale price must be greater than 0 and lower than the regular price."));
        if (plan.DurationDays < 1) throw new ArgumentException(Lang.Pick(
            "Thời hạn gói phải từ 1 ngày.",
            "Plan duration must be at least 1 day."));
        if (plan.MaxDevices is < 1 or > 50) throw new ArgumentException(Lang.Pick(
            "Số thiết bị phải từ 1 đến 50.",
            "Number of devices must be between 1 and 50."));
    }

    public async Task DeletePlanAsync(Guid id)
    {
        _guard.EnsureAdmin();
        if (await _planRepository.IsUsedAsync(id))
            throw new InvalidOperationException(Lang.Pick(
                "Gói này đã có người mua nên không xoá được. Hãy tắt gói để ngừng bán.",
                "This plan has been purchased and can't be deleted. Turn it off to stop selling it."));
        await _planRepository.DeleteAsync(id);
    }

    public Task<SubscriptionDto> SubscribeAsync(Guid customerId, SubscribeRequest request)
    {
        // Chưa nối cổng thanh toán nào: PaymentId do client gửi lên không ai xác minh, nhận
        // là cho không gói trả phí. Mở lại khi đã kiểm được giao dịch với bên thu tiền.
        throw new InvalidOperationException(Lang.Pick(
            "Gói nâng cấp sắp ra mắt, hiện chưa đăng ký được.",
            "Paid plans are coming soon and aren't available yet."));
    }

    public async Task<SubscriptionDto> CreateSubscriptionAsync(CreateSubscriptionRequest request)
    {
        // Cấp gói mà không qua thanh toán là quyền của admin, kể cả khi khách tự cấp cho mình.
        _guard.EnsureAdmin();

        var plan = await _planRepository.GetByIdAsync(request.SubscriptionPlanId);
        if (plan == null) throw new InvalidOperationException(Lang.Pick("Không tìm thấy gói đăng ký.", "Plan not found."));

        var subscription = new Subscription
        {
            CustomerId = request.CustomerId,
            SubscriptionPlanId = request.SubscriptionPlanId,
            StartDate = DateTime.UtcNow,
            EndDate = DateTime.UtcNow.AddDays(plan.DurationDays),
            Amount = plan.DiscountedPrice ?? plan.Price,
            PaymentMethod = request.PaymentMethod,
            PaymentId = request.PaymentId,
            Status = "Active"
        };

        await _subscriptionRepository.AddAsync(subscription);
        return MapSubscriptionToDto(subscription);
    }

    public async Task<SubscriptionDto> CancelSubscriptionAsync(Guid id)
    {
        var subscription = await _subscriptionRepository.GetByIdAsync(id);
        if (subscription == null) throw new InvalidOperationException(Lang.Pick(
            "Không tìm thấy lượt đăng ký gói.",
            "Subscription not found."));

        _guard.EnsureCustomer(subscription.CustomerId);

        // Chỉ đổi ở đây thì Google vẫn trừ tiền mỗi tháng.
        if (subscription.PaymentMethod == PaymentMethods.GooglePlay)
            throw new InvalidOperationException(Lang.Pick(
                "Gói này mua qua Google Play, hãy huỷ trong Google Play.",
                "This plan was bought through Google Play. Cancel it in Google Play."));

        subscription.Status = "Cancelled";
        await _subscriptionRepository.UpdateAsync(subscription);
        return MapSubscriptionToDto(subscription);
    }

    private static SubscriptionPlanDto MapPlanToDto(SubscriptionPlan plan)
    {
        return new SubscriptionPlanDto
        {
            Id = plan.Id,
            Name = plan.Name,
            Description = plan.Description,
            PlanType = plan.PlanType,
            Category = plan.Category,
            Price = plan.Price,
            DiscountedPrice = plan.DiscountedPrice,
            DurationDays = plan.DurationDays,
            IsActive = plan.IsActive,
            SortOrder = plan.SortOrder,
            MaxDevices = plan.MaxDevices,
            GooglePlayProductId = plan.GooglePlayProductId
        };
    }

    internal static SubscriptionDto MapSubscriptionToDto(Subscription subscription)
    {
        return new SubscriptionDto
        {
            Id = subscription.Id,
            CustomerId = subscription.CustomerId,
            SubscriptionPlanId = subscription.SubscriptionPlanId,
            PlanName = subscription.SubscriptionPlan?.Name ?? "",
            PlanCategory = subscription.SubscriptionPlan?.Category ?? "",
            StartDate = subscription.StartDate,
            EndDate = subscription.EndDate,
            Amount = subscription.Amount,
            PaymentMethod = subscription.PaymentMethod,
            PaymentId = subscription.PaymentId,
            Status = subscription.Status
        };
    }
}
