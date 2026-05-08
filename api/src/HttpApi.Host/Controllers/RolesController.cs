using Api.Src.Application.Role.DTOs;
using Api.Src.Application.Role.Services;
using Api.Src.Infrastructure.Auth;
using Api.Shared.Application.Common;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Api.Src.HttpApi.Host.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
[RequirePermission("roles.view")]
public class RolesController : ControllerBase
{
    private readonly IRoleService _roleService;

    public RolesController(IRoleService roleService)
    {
        _roleService = roleService;
    }

    /// <summary>
    /// Get all roles
    /// </summary>
    [HttpGet]
    [ProducesResponseType(typeof(ApiResponse<IEnumerable<RoleListDto>>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetAll([FromQuery] bool? isActive, CancellationToken ct)
    {
        var result = await _roleService.GetAllAsync(isActive, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<IEnumerable<RoleListDto>>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Get role by ID
    /// </summary>
    [HttpGet("{id}")]
    [ProducesResponseType(typeof(ApiResponse<RoleDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetById(int id, CancellationToken ct)
    {
        var result = await _roleService.GetByIdAsync(id, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<RoleDto>.Ok(result.Value))
            : NotFound(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Create new role
    /// </summary>
    [HttpPost]
    [RequirePermission("roles.create")]
    [ProducesResponseType(typeof(ApiResponse<RoleDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> Create([FromBody] CreateRoleRequest request, CancellationToken ct)
    {
        if (!ModelState.IsValid)
        {
            return BadRequest(ApiResponse.Fail("Validation failed", "VALIDATION_ERROR"));
        }

        var result = await _roleService.CreateAsync(request, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<RoleDto>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Update role
    /// </summary>
    [HttpPut("{id}")]
    [RequirePermission("roles.edit")]
    [ProducesResponseType(typeof(ApiResponse<RoleDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> Update(int id, [FromBody] UpdateRoleRequest request, CancellationToken ct)
    {
        var result = await _roleService.UpdateAsync(id, request, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<RoleDto>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Delete role
    /// </summary>
    [HttpDelete("{id}")]
    [RequirePermission("roles.delete")]
    [ProducesResponseType(typeof(ApiResponse), StatusCodes.Status200OK)]
    public async Task<IActionResult> Delete(int id, CancellationToken ct)
    {
        var result = await _roleService.DeleteAsync(id, ct);
        return result.IsSuccess
            ? Ok(ApiResponse.Ok())
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Set permissions for role
    /// </summary>
    [HttpPut("{id}/permissions")]
    [RequirePermission("roles.edit")]
    [ProducesResponseType(typeof(ApiResponse), StatusCodes.Status200OK)]
    public async Task<IActionResult> SetPermissions(int id, [FromBody] SetRolePermissionsRequest request, CancellationToken ct)
    {
        request.RoleId = id;
        var result = await _roleService.SetPermissionsAsync(request, ct);
        return result.IsSuccess
            ? Ok(ApiResponse.Ok())
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Add permission to role
    /// </summary>
    [HttpPost("{roleId}/permissions/{permissionId}")]
    [RequirePermission("roles.edit")]
    [ProducesResponseType(typeof(ApiResponse), StatusCodes.Status200OK)]
    public async Task<IActionResult> AddPermission(int roleId, int permissionId, CancellationToken ct)
    {
        var result = await _roleService.AddPermissionAsync(roleId, permissionId, ct);
        return result.IsSuccess
            ? Ok(ApiResponse.Ok())
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Remove permission from role
    /// </summary>
    [HttpDelete("{roleId}/permissions/{permissionId}")]
    [RequirePermission("roles.edit")]
    [ProducesResponseType(typeof(ApiResponse), StatusCodes.Status200OK)]
    public async Task<IActionResult> RemovePermission(int roleId, int permissionId, CancellationToken ct)
    {
        var result = await _roleService.RemovePermissionAsync(roleId, permissionId, ct);
        return result.IsSuccess
            ? Ok(ApiResponse.Ok())
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }
}