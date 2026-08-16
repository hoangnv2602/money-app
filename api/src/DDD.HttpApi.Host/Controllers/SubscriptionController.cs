using Microsoft.AspNetCore.Mvc;
using DDD.Application.Subscription;
using DDD.Application.Contracts.Subscription;

using DDD.Application.Contracts.Authorization;
using DDD.Domain.Authorization;
namespace DDD.HttpApi.Host.Controllers;

[ApiController]
[Route("api/subscriptions")]
public class SubscriptionController : BaseApiController
{
    private readonly ISubscriptionService _subscriptionService;

    public SubscriptionController(ISubscriptionService subscriptionService)
    {
        _subscriptionService = subscriptionService;
    }

    [HttpGet("plans")]


    [RequirePermission(PermissionDefinitions.SubscriptionPlans.View)]
    [AllowCustomer]
    public async Task<ActionResult<List<SubscriptionPlanDto>>> GetAllPlans()
    {
        var plans = await _subscriptionService.GetAllPlansAsync();
        return Ok(plans);
    }

    [HttpGet("plans/active")]


    [RequirePermission(PermissionDefinitions.SubscriptionPlans.View)]
    [AllowCustomer]
    public async Task<ActionResult<List<SubscriptionPlanDto>>> GetActivePlans()
    {
        var plans = await _subscriptionService.GetActivePlansAsync();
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
    /// Gói đang dùng của chính người đang đăng nhập. Trả 204 khi chưa đăng ký gói nào —
    /// "chưa mua gói" là trạng thái bình thường, không phải lỗi 404.
    /// </summary>
    [HttpGet("me")]
    public async Task<ActionResult<SubscriptionDto>> GetMine()
    {
        var subscription = await _subscriptionService.GetActiveSubscriptionAsync(CurrentCustomerId);
        if (subscription == null) return NoContent();
        return Ok(subscription);
    }

    /// <summary>Đăng ký gói cho chính mình.</summary>
    [HttpPost("me")]
    public async Task<ActionResult<SubscriptionDto>> Subscribe([FromBody] SubscribeRequest request)
    {
        return Ok(await _subscriptionService.SubscribeAsync(CurrentCustomerId, request));
    }

    /// <summary>Huỷ gói đang dùng của chính mình.</summary>
    [HttpDelete("me")]
    public async Task<ActionResult<SubscriptionDto>> CancelMine()
    {
        var active = await _subscriptionService.GetActiveSubscriptionAsync(CurrentCustomerId)
            ?? throw new KeyNotFoundException("Không có gói nào đang hoạt động.");

        return Ok(await _subscriptionService.CancelSubscriptionAsync(active.Id));
    }

    [HttpGet("customer/{customerId:guid}/active")]
    public async Task<ActionResult<SubscriptionDto>> GetActiveSubscription(Guid customerId)
    {
        var subscription = await _subscriptionService.GetActiveSubscriptionAsync(customerId);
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