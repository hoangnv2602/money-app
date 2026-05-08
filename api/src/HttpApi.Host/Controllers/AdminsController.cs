using Api.Src.Application.Admin.DTOs;
using Api.Src.Application.Admin.Services;
using Api.Src.Infrastructure.Auth;
using Api.Shared.Application.Common;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Api.Src.HttpApi.Host.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
[RequirePermission("admins.view")]
public class AdminsController : ControllerBase
{
    private readonly IAdminService _adminService;

    public AdminsController(IAdminService adminService)
    {
        _adminService = adminService;
    }

    /// <summary>
    /// Get all admins with pagination
    /// </summary>
    [HttpGet]
    [ProducesResponseType(typeof(ApiResponse<AdminPagedResult>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetAll(
        [FromQuery] int page = 1, 
        [FromQuery] int pageSize = 10, 
        [FromQuery] string? search = null,
        CancellationToken ct = default)
    {
        var result = await _adminService.GetAllAsync(page, pageSize, search, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<AdminPagedResult>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Get admin by ID
    /// </summary>
    [HttpGet("{id}")]
    [ProducesResponseType(typeof(ApiResponse<AdminDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetById(int id, CancellationToken ct)
    {
        var result = await _adminService.GetByIdAsync(id, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<AdminDto>.Ok(result.Value))
            : NotFound(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Create new admin
    /// </summary>
    [HttpPost]
    [RequirePermission("admins.create")]
    [ProducesResponseType(typeof(ApiResponse<AdminDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> Create([FromBody] CreateAdminRequest request, CancellationToken ct)
    {
        if (!ModelState.IsValid)
        {
            return BadRequest(ApiResponse.Fail("Validation failed", "VALIDATION_ERROR"));
        }

        var result = await _adminService.CreateAsync(request, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<AdminDto>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Update admin
    /// </summary>
    [HttpPut("{id}")]
    [RequirePermission("admins.edit")]
    [ProducesResponseType(typeof(ApiResponse<AdminDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> Update(int id, [FromBody] UpdateAdminRequest request, CancellationToken ct)
    {
        var result = await _adminService.UpdateAsync(id, request, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<AdminDto>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Delete admin (soft delete)
    /// </summary>
    [HttpDelete("{id}")]
    [RequirePermission("admins.delete")]
    [ProducesResponseType(typeof(ApiResponse), StatusCodes.Status200OK)]
    public async Task<IActionResult> Delete(int id, CancellationToken ct)
    {
        var result = await _adminService.DeleteAsync(id, ct);
        return result.IsSuccess
            ? Ok(ApiResponse.Ok())
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Set admin active status
    /// </summary>
    [HttpPut("{id}/active")]
    [RequirePermission("admins.edit")]
    [ProducesResponseType(typeof(ApiResponse), StatusCodes.Status200OK)]
    public async Task<IActionResult> SetActive(int id, [FromBody] SetActiveRequest request, CancellationToken ct)
    {
        var result = await _adminService.SetActiveAsync(id, request.IsActive, ct);
        return result.IsSuccess
            ? Ok(ApiResponse.Ok())
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }
}

public class SetActiveRequest
{
    public bool IsActive { get; set; }
}