using DDD.Authorization;
using DDD.HttpApi;
using DDD.Localization;
using DDD.Permissions;
using Microsoft.AspNetCore.Mvc;

namespace DDD.Subscriptions;

[ApiController]
[Route("api/subscriptions")]
public class SubscriptionController : BaseApiController
{
    private readonly ISubscriptionService _subscriptionService;
    private readonly IPlanLimitService _planLimits;
    private readonly IStorePurchaseService _storePurchases;

    public SubscriptionController(
        ISubscriptionService subscriptionService,
        IPlanLimitService planLimits,
        IStorePurchaseService storePurchases)
    {
        _subscriptionService = subscriptionService;
        _planLimits = planLimits;
        _storePurchases = storePurchases;
    }

    [HttpGet("plans")]


    [RequirePermission(PermissionDefinitions.SubscriptionPlans.View)]
    [AllowCustomer]
    public async Task<ActionResult<List<SubscriptionPlanDto>>> GetAllPlans([FromQuery] string? category = null)
    {
        var plans = await _subscriptionService.GetAllPlansAsync(category);
        return Ok(plans);
    }

    /// <summary>
    /// Gói đang mở bán. Không truyền <c>category</c> thì lấy mọi loại; app hỏi riêng
    /// <c>category=App</c> hoặc <c>category=BankLinking</c> tuỳ màn nâng cấp nào.
    /// </summary>
    [HttpGet("plans/active")]


    [RequirePermission(PermissionDefinitions.SubscriptionPlans.View)]
    [AllowCustomer]
    public async Task<ActionResult<List<SubscriptionPlanDto>>> GetActivePlans([FromQuery] string? category = null)
    {
        var plans = await _subscriptionService.GetActivePlansAsync(category);
        return Ok(plans);
    }

    [HttpGet("plans/{id:guid}")]


    [RequirePermission(PermissionDefinitions.SubscriptionPlans.View)]
    [AllowCustomer]
    public async Task<ActionResult<SubscriptionPlanDto>> GetPlanById(Guid id)
    {
        var plan = await _subscriptionService.GetPlanByIdAsync(id);
        if (plan == null) return NotFound();
        return Ok(plan);
    }

    [HttpPost("plans")]


    [RequirePermission(PermissionDefinitions.SubscriptionPlans.Create)]
    public async Task<ActionResult<SubscriptionPlanDto>> CreatePlan([FromBody] CreateSubscriptionPlanRequest request)
    {
        var plan = await _subscriptionService.CreatePlanAsync(request);
        return CreatedAtAction(nameof(GetPlanById), new { id = plan.Id }, plan);
    }

    [HttpPut("plans/{id:guid}")]


    [RequirePermission(PermissionDefinitions.SubscriptionPlans.Update)]
    public async Task<ActionResult<SubscriptionPlanDto>> UpdatePlan(Guid id, [FromBody] UpdateSubscriptionPlanRequest request)
    {
        try
        {
            var plan = await _subscriptionService.UpdatePlanAsync(id, request);
            return Ok(plan);
        }
        catch (InvalidOperationException)
        {
            return NotFound();
        }
    }

    [HttpDelete("plans/{id:guid}")]


    [RequirePermission(PermissionDefinitions.SubscriptionPlans.Delete)]
    public async Task<IActionResult> DeletePlan(Guid id)
    {
        await _subscriptionService.DeletePlanAsync(id);
        return NoContent();
    }

    /// <summary>
    /// Gói đang dùng của chính người đang đăng nhập, trong một loại gói (mặc định
    /// "App" — xem <see cref="SubscriptionPlanCategories"/>). Trả 204 khi chưa đăng ký
    /// gói nào — "chưa mua gói" là trạng thái bình thường, không phải lỗi 404.
    /// </summary>
    [HttpGet("me")]
    public async Task<ActionResult<SubscriptionDto>> GetMine(
        [FromQuery] string category = SubscriptionPlanCategories.App)
    {
        var subscription = await _subscriptionService.GetActiveSubscriptionAsync(CurrentCustomerId, category);
        if (subscription == null) return NoContent();
        return Ok(subscription);
    }

    /// <summary>Hạn mức đang áp dụng cho người đang đăng nhập.</summary>
    [HttpGet("limits")]
    public async Task<ActionResult<PlanLimitsDto>> GetMyLimits() =>
        Ok(await _planLimits.GetAsync(CurrentCustomerId));

    /// <summary>Đăng ký gói cho chính mình. Loại gói lấy từ chính gói được chọn.</summary>
    [HttpPost("me")]
    public async Task<ActionResult<SubscriptionDto>> Subscribe([FromBody] SubscribeRequest request)
    {
        return Ok(await _subscriptionService.SubscribeAsync(CurrentCustomerId, request));
    }

    /// <summary>
    /// Mở gói theo một lần mua trên Google Play, cũng dùng để khôi phục gói đã mua. Trả 204 khi lần mua chưa
    /// dùng được, ví dụ Google còn chờ khách trả tiền.
    /// </summary>
    [HttpPost("google-play")]
    public async Task<ActionResult<SubscriptionDto>> RegisterGooglePlay([FromBody] GooglePlayPurchaseRequest request)
    {
        var subscription = await _storePurchases.RegisterGooglePlayAsync(CurrentCustomerId, request);
        if (subscription == null) return NoContent();
        return Ok(subscription);
    }

    /// <summary>Huỷ gói đang dùng của chính mình trong một loại gói (mặc định "App").</summary>
    [HttpDelete("me")]
    public async Task<ActionResult<SubscriptionDto>> CancelMine(
        [FromQuery] string category = SubscriptionPlanCategories.App)
    {
        var active = await _subscriptionService.GetActiveSubscriptionAsync(CurrentCustomerId, category)
            ?? throw new KeyNotFoundException(Lang.Pick("Không có gói nào đang hoạt động.", "There's no active plan."));

        return Ok(await _subscriptionService.CancelSubscriptionAsync(active.Id));
    }

    [HttpGet("customer/{customerId:guid}/active")]
    public async Task<ActionResult<SubscriptionDto>> GetActiveSubscription(
        Guid customerId, [FromQuery] string category = SubscriptionPlanCategories.App)
    {
        var subscription = await _subscriptionService.GetActiveSubscriptionAsync(customerId, category);
        if (subscription == null) return NotFound();
        return Ok(subscription);
    }

    [HttpPost]
    public async Task<ActionResult<SubscriptionDto>> Create([FromBody] CreateSubscriptionRequest request)
    {
        var subscription = await _subscriptionService.CreateSubscriptionAsync(request);
        return Created("", subscription);
    }

    [HttpPut("{id:guid}/cancel")]
    public async Task<ActionResult<SubscriptionDto>> Cancel(Guid id)
    {
        try
        {
            var subscription = await _subscriptionService.CancelSubscriptionAsync(id);
            return Ok(subscription);
        }
        catch (InvalidOperationException)
        {
            return NotFound();
        }
    }
}
