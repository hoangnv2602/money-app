using Microsoft.AspNetCore.Mvc;
using DDD.Application.Subscription;
using DDD.Application.Contracts.Subscription;

namespace DDD.HttpApi.Host.Controllers;

[ApiController]
[Route("api/subscriptions")]
public class SubscriptionController : ControllerBase
{
    private readonly ISubscriptionService _subscriptionService;

    public SubscriptionController(ISubscriptionService subscriptionService)
    {
        _subscriptionService = subscriptionService;
    }

    [HttpGet("plans")]
    public async Task<ActionResult<List<SubscriptionPlanDto>>> GetAllPlans()
    {
        var plans = await _subscriptionService.GetAllPlansAsync();
        return Ok(plans);
    }

    [HttpGet("plans/active")]
    public async Task<ActionResult<List<SubscriptionPlanDto>>> GetActivePlans()
    {
        var plans = await _subscriptionService.GetActivePlansAsync();
        return Ok(plans);
    }

    [HttpGet("plans/{id}")]
    public async Task<ActionResult<SubscriptionPlanDto>> GetPlanById(Guid id)
    {
        var plan = await _subscriptionService.GetPlanByIdAsync(id);
        if (plan == null) return NotFound();
        return Ok(plan);
    }

    [HttpPost("plans")]
    public async Task<ActionResult<SubscriptionPlanDto>> CreatePlan([FromBody] CreateSubscriptionPlanRequest request)
    {
        var plan = await _subscriptionService.CreatePlanAsync(request);
        return CreatedAtAction(nameof(GetPlanById), new { id = plan.Id }, plan);
    }

    [HttpPut("plans/{id}")]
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

    [HttpDelete("plans/{id}")]
    public async Task<IActionResult> DeletePlan(Guid id)
    {
        await _subscriptionService.DeletePlanAsync(id);
        return NoContent();
    }

    [HttpGet("customer/{customerId}/active")]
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

    [HttpPut("{id}/cancel")]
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