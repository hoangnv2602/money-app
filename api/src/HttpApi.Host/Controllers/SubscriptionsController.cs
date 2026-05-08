using Api.Src.Application.Subscription.DTOs;
using Api.Src.Application.Subscription.Services;
using Api.Src.Infrastructure.Auth;
using Api.Shared.Application.Common;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Api.Src.HttpApi.Host.Controllers;

[ApiController]
[Route("api/subscriptions")]
[Authorize]
[RequirePermission("subscriptions.view")]
public class SubscriptionsController : ControllerBase
{
    private readonly ISubscriptionService _subscriptionService;

    public SubscriptionsController(ISubscriptionService subscriptionService)
    {
        _subscriptionService = subscriptionService;
    }

    /// <summary>
    /// Get all subscriptions with pagination
    /// </summary>
    [HttpGet]
    [ProducesResponseType(typeof(ApiResponse<SubscriptionPagedResult>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetAll(
        [FromQuery] int page = 1, 
        [FromQuery] int pageSize = 10, 
        [FromQuery] string? status = null,
        CancellationToken ct = default)
    {
        var result = await _subscriptionService.GetAllAsync(page, pageSize, status, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<SubscriptionPagedResult>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Get subscription by ID
    /// </summary>
    [HttpGet("{id}")]
    [ProducesResponseType(typeof(ApiResponse<SubscriptionDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetById(int id, CancellationToken ct)
    {
        var result = await _subscriptionService.GetByIdAsync(id, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<SubscriptionDto>.Ok(result.Value))
            : NotFound(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Get active subscription by customer ID
    /// </summary>
    [HttpGet("customer/{customerId}/active")]
    [ProducesResponseType(typeof(ApiResponse<SubscriptionDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetActiveByCustomer(int customerId, CancellationToken ct)
    {
        var result = await _subscriptionService.GetActiveByCustomerIdAsync(customerId, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<SubscriptionDto>.Ok(result.Value))
            : NotFound(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Create new subscription
    /// </summary>
    [HttpPost]
    [RequirePermission("subscriptions.edit")]
    [ProducesResponseType(typeof(ApiResponse<SubscriptionDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> Create([FromBody] CreateSubscriptionRequest request, CancellationToken ct)
    {
        if (!ModelState.IsValid)
        {
            return BadRequest(ApiResponse.Fail("Validation failed", "VALIDATION_ERROR"));
        }

        var result = await _subscriptionService.CreateAsync(request, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<SubscriptionDto>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Update subscription
    /// </summary>
    [HttpPut("{id}")]
    [RequirePermission("subscriptions.edit")]
    [ProducesResponseType(typeof(ApiResponse<SubscriptionDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> Update(int id, [FromBody] UpdateSubscriptionRequest request, CancellationToken ct)
    {
        var result = await _subscriptionService.UpdateAsync(id, request, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<SubscriptionDto>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Delete subscription
    /// </summary>
    [HttpDelete("{id}")]
    [RequirePermission("subscriptions.delete")]
    [ProducesResponseType(typeof(ApiResponse), StatusCodes.Status200OK)]
    public async Task<IActionResult> Delete(int id, CancellationToken ct)
    {
        var result = await _subscriptionService.DeleteAsync(id, ct);
        return result.IsSuccess
            ? Ok(ApiResponse.Ok())
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Activate subscription
    /// </summary>
    [HttpPost("{id}/activate")]
    [RequirePermission("subscriptions.edit")]
    [ProducesResponseType(typeof(ApiResponse), StatusCodes.Status200OK)]
    public async Task<IActionResult> Activate(int id, CancellationToken ct)
    {
        var result = await _subscriptionService.ActivateAsync(id, ct);
        return result.IsSuccess
            ? Ok(ApiResponse.Ok())
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Cancel subscription
    /// </summary>
    [HttpPost("{id}/cancel")]
    [RequirePermission("subscriptions.edit")]
    [ProducesResponseType(typeof(ApiResponse), StatusCodes.Status200OK)]
    public async Task<IActionResult> Cancel(int id, CancellationToken ct)
    {
        var result = await _subscriptionService.CancelAsync(id, ct);
        return result.IsSuccess
            ? Ok(ApiResponse.Ok())
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }
}