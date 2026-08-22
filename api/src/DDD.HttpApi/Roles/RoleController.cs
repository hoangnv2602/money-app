using DDD.Authorization;
using DDD.Common;
using DDD.Permissions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace DDD.Roles;

[ApiController]
[Route("api/roles")]
[Authorize]
public class RoleController : ControllerBase
{
    private readonly IRoleService _roleService;

    public RoleController(IRoleService roleService)
    {
        _roleService = roleService;
    }

    [HttpGet]
    [RequirePermission(PermissionDefinitions.Roles.View)]
    public async Task<ActionResult<PagedResult<RoleDto>>> GetAll(
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 10,
        [FromQuery] string? search = null,
        [FromQuery] string? isActive = null)
    {
        bool? activeFilter = isActive switch
        {
            "true" => true,
            "false" => false,
            _ => null
        };

        return Ok(await _roleService.GetAllAsync(page, pageSize, search, activeFilter));
    }

    [HttpGet("{id:guid}")]
    [RequirePermission(PermissionDefinitions.Roles.View)]
    public async Task<ActionResult<RoleDto>> GetById(Guid id)
    {
        var role = await _roleService.GetByIdAsync(id);
        return role is null ? NotFound() : Ok(role);
    }

    [HttpPost]
    [RequirePermission(PermissionDefinitions.Roles.Create)]
    public async Task<ActionResult<RoleDto>> Create([FromBody] CreateRoleRequest request)
    {
        var role = await _roleService.CreateAsync(request);
        return CreatedAtAction(nameof(GetById), new { id = role.Id }, role);
    }

    // Không bọc try/catch: middleware ánh xạ KeyNotFoundException thành 404. Bắt Exception
    // ở đây từng biến mọi lỗi — kể cả lỗi lưu DB — thành 404 và che mất nguyên nhân thật.
    [HttpPut("{id:guid}")]
    [RequirePermission(PermissionDefinitions.Roles.Update)]
    public async Task<ActionResult<RoleDto>> Update(Guid id, [FromBody] UpdateRoleRequest request)
        => Ok(await _roleService.UpdateAsync(id, request));

    [HttpDelete("{id:guid}")]
    [RequirePermission(PermissionDefinitions.Roles.Delete)]
    public async Task<IActionResult> Delete(Guid id)
    {
        await _roleService.DeleteAsync(id);
        return NoContent();
    }
}
