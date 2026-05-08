using Api.Src.Application.Budget.DTOs;
using Api.Src.Application.Budget.Services;
using Api.Src.Infrastructure.Auth;
using Api.Shared.Application.Common;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Api.Src.HttpApi.Host.Controllers;

[ApiController]
[Route("api/budgets")]
[Authorize]
[RequirePermission("categories.view")] // Reuse categories permission for budget management
public class BudgetsController : ControllerBase
{
    private readonly IBudgetService _budgetService;

    public BudgetsController(IBudgetService budgetService)
    {
        _budgetService = budgetService;
    }

    /// <summary>
    /// Get all budgets with pagination
    /// </summary>
    [HttpGet]
    [ProducesResponseType(typeof(ApiResponse<BudgetPagedResult>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetAll(
        [FromQuery] int page = 1, 
        [FromQuery] int pageSize = 10, 
        [FromQuery] string? search = null,
        CancellationToken ct = default)
    {
        var result = await _budgetService.GetAllAsync(page, pageSize, search, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<BudgetPagedResult>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Get budget by ID
    /// </summary>
    [HttpGet("{id}")]
    [ProducesResponseType(typeof(ApiResponse<BudgetDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetById(int id, CancellationToken ct)
    {
        var result = await _budgetService.GetByIdAsync(id, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<BudgetDto>.Ok(result.Value))
            : NotFound(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Get budgets by customer ID
    /// </summary>
    [HttpGet("customer/{customerId}")]
    [ProducesResponseType(typeof(ApiResponse<IEnumerable<BudgetDto>>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetByCustomerId(int customerId, CancellationToken ct)
    {
        var result = await _budgetService.GetByCustomerIdAsync(customerId, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<IEnumerable<BudgetDto>>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Create new budget
    /// </summary>
    [HttpPost]
    [RequirePermission("categories.edit")]
    [ProducesResponseType(typeof(ApiResponse<BudgetDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> Create([FromBody] CreateBudgetRequest request, CancellationToken ct)
    {
        if (!ModelState.IsValid)
        {
            return BadRequest(ApiResponse.Fail("Validation failed", "VALIDATION_ERROR"));
        }

        var result = await _budgetService.CreateAsync(request, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<BudgetDto>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Update budget
    /// </summary>
    [HttpPut("{id}")]
    [RequirePermission("categories.edit")]
    [ProducesResponseType(typeof(ApiResponse<BudgetDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> Update(int id, [FromBody] UpdateBudgetRequest request, CancellationToken ct)
    {
        var result = await _budgetService.UpdateAsync(id, request, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<BudgetDto>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Delete budget (soft delete)
    /// </summary>
    [HttpDelete("{id}")]
    [RequirePermission("categories.delete")]
    [ProducesResponseType(typeof(ApiResponse), StatusCodes.Status200OK)]
    public async Task<IActionResult> Delete(int id, CancellationToken ct)
    {
        var result = await _budgetService.DeleteAsync(id, ct);
        return result.IsSuccess
            ? Ok(ApiResponse.Ok())
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Set budget active status
    /// </summary>
    [HttpPut("{id}/active")]
    [RequirePermission("categories.edit")]
    [ProducesResponseType(typeof(ApiResponse), StatusCodes.Status200OK)]
    public async Task<IActionResult> SetActive(int id, [FromBody] BudgetSetActiveRequest request, CancellationToken ct)
    {
        var result = await _budgetService.SetActiveAsync(id, request.IsActive, ct);
        return result.IsSuccess
            ? Ok(ApiResponse.Ok())
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }
}

public class BudgetSetActiveRequest
{
    public bool IsActive { get; set; }
}