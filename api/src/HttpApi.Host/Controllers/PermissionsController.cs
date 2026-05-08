using Api.Src.Application.Permission.DTOs;
using Api.Src.Application.Permission.Services;
using Api.Src.Infrastructure.Auth;
using Api.Shared.Application.Common;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Api.Src.HttpApi.Host.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
[RequirePermission("roles.view")]
public class PermissionsController : ControllerBase
{
    private readonly IPermissionService _permissionService;

    public PermissionsController(IPermissionService permissionService)
    {
        _permissionService = permissionService;
    }

    /// <summary>
    /// Get all permissions grouped by category
    /// </summary>
    [HttpGet]
    [ProducesResponseType(typeof(ApiResponse<IEnumerable<PermissionGroupDto>>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetGrouped(CancellationToken ct)
    {
        var result = await _permissionService.GetGroupedAsync(ct);
        return result.IsSuccess
            ? Ok(ApiResponse<IEnumerable<PermissionGroupDto>>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Get all permissions
    /// </summary>
    [HttpGet("all")]
    [ProducesResponseType(typeof(ApiResponse<IEnumerable<PermissionDto>>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetAll(CancellationToken ct)
    {
        var result = await _permissionService.GetAllAsync(ct);
        return result.IsSuccess
            ? Ok(ApiResponse<IEnumerable<PermissionDto>>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Get permission by ID
    /// </summary>
    [HttpGet("{id}")]
    [ProducesResponseType(typeof(ApiResponse<PermissionDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetById(int id, CancellationToken ct)
    {
        var result = await _permissionService.GetByIdAsync(id, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<PermissionDto>.Ok(result.Value))
            : NotFound(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Get permissions by role ID
    /// </summary>
    [HttpGet("role/{roleId}")]
    [ProducesResponseType(typeof(ApiResponse<IEnumerable<PermissionDto>>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetByRoleId(int roleId, CancellationToken ct)
    {
        var result = await _permissionService.GetByRoleIdAsync(roleId, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<IEnumerable<PermissionDto>>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Get permission categories
    /// </summary>
    [HttpGet("categories")]
    [ProducesResponseType(typeof(ApiResponse<IEnumerable<string>>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetCategories(CancellationToken ct)
    {
        var result = await _permissionService.GetCategoriesAsync(ct);
        return result.IsSuccess
            ? Ok(ApiResponse<IEnumerable<string>>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Create new permission
    /// </summary>
    [HttpPost]
    [RequirePermission("roles.edit")]
    [ProducesResponseType(typeof(ApiResponse<PermissionDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> Create([FromBody] CreatePermissionRequest request, CancellationToken ct)
    {
        if (!ModelState.IsValid)
        {
            return BadRequest(ApiResponse.Fail("Validation failed", "VALIDATION_ERROR"));
        }

        var result = await _permissionService.CreateAsync(request, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<PermissionDto>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Update permission
    /// </summary>
    [HttpPut("{id}")]
    [RequirePermission("roles.edit")]
    [ProducesResponseType(typeof(ApiResponse<PermissionDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> Update(int id, [FromBody] UpdatePermissionRequest request, CancellationToken ct)
    {
        var result = await _permissionService.UpdateAsync(id, request, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<PermissionDto>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Delete permission
    /// </summary>
    [HttpDelete("{id}")]
    [RequirePermission("roles.edit")]
    [ProducesResponseType(typeof(ApiResponse), StatusCodes.Status200OK)]
    public async Task<IActionResult> Delete(int id, CancellationToken ct)
    {
        var result = await _permissionService.DeleteAsync(id, ct);
        return result.IsSuccess
            ? Ok(ApiResponse.Ok())
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }
}