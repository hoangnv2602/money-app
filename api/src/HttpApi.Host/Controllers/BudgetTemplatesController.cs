using Api.Src.Application.BudgetTemplate.DTOs;
using Api.Src.Application.BudgetTemplate.Services;
using Api.Src.Infrastructure.Auth;
using Api.Shared.Application.Common;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Api.Src.HttpApi.Host.Controllers;

[ApiController]
[Route("api/budget-templates")]
[Authorize]
[RequirePermission("budgets.view")]
public class BudgetTemplatesController : ControllerBase
{
    private readonly IBudgetTemplateService _budgetTemplateService;

    public BudgetTemplatesController(IBudgetTemplateService budgetTemplateService)
    {
        _budgetTemplateService = budgetTemplateService;
    }

    /// <summary>
    /// Get all budget templates with pagination
    /// </summary>
    [HttpGet]
    [ProducesResponseType(typeof(ApiResponse<BudgetTemplatePagedResult>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetAll(
        [FromQuery] int page = 1, 
        [FromQuery] int pageSize = 10, 
        [FromQuery] string? search = null,
        CancellationToken ct = default)
    {
        var result = await _budgetTemplateService.GetAllAsync(page, pageSize, search, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<BudgetTemplatePagedResult>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Get budget template by ID
    /// </summary>
    [HttpGet("{id}")]
    [ProducesResponseType(typeof(ApiResponse<BudgetTemplateDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetById(int id, CancellationToken ct)
    {
        var result = await _budgetTemplateService.GetByIdAsync(id, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<BudgetTemplateDto>.Ok(result.Value))
            : NotFound(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Create new budget template
    /// </summary>
    [HttpPost]
    [RequirePermission("budgets.edit")]
    [ProducesResponseType(typeof(ApiResponse<BudgetTemplateDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> Create([FromBody] CreateBudgetTemplateRequest request, CancellationToken ct)
    {
        if (!ModelState.IsValid)
        {
            return BadRequest(ApiResponse.Fail("Validation failed", "VALIDATION_ERROR"));
        }

        var result = await _budgetTemplateService.CreateAsync(request, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<BudgetTemplateDto>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Update budget template
    /// </summary>
    [HttpPut("{id}")]
    [RequirePermission("budgets.edit")]
    [ProducesResponseType(typeof(ApiResponse<BudgetTemplateDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> Update(int id, [FromBody] UpdateBudgetTemplateRequest request, CancellationToken ct)
    {
        var result = await _budgetTemplateService.UpdateAsync(id, request, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<BudgetTemplateDto>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Delete budget template
    /// </summary>
    [HttpDelete("{id}")]
    [RequirePermission("budgets.delete")]
    [ProducesResponseType(typeof(ApiResponse), StatusCodes.Status200OK)]
    public async Task<IActionResult> Delete(int id, CancellationToken ct)
    {
        var result = await _budgetTemplateService.DeleteAsync(id, ct);
        return result.IsSuccess
            ? Ok(ApiResponse.Ok())
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Set budget template active status
    /// </summary>
    [HttpPut("{id}/active")]
    [RequirePermission("budgets.edit")]
    [ProducesResponseType(typeof(ApiResponse), StatusCodes.Status200OK)]
    public async Task<IActionResult> SetActive(int id, [FromBody] BudgetTemplateSetActiveRequest request, CancellationToken ct)
    {
        var result = await _budgetTemplateService.SetActiveAsync(id, request.IsActive, ct);
        return result.IsSuccess
            ? Ok(ApiResponse.Ok())
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }
}

public class BudgetTemplateSetActiveRequest
{
    public bool IsActive { get; set; }
}