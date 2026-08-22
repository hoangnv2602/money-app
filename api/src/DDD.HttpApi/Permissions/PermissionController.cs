using DDD.Authorization;
using DDD.Common;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace DDD.Permissions;

[ApiController]
[Route("api/permissions")]
[Authorize]
public class PermissionController : ControllerBase
{
    // Chỉ đọc: quyền do seeder ghi từ PermissionDefinitions, không tạo từ web admin.

    private readonly IPermissionService _permissionService;

    public PermissionController(IPermissionService permissionService)
    {
        _permissionService = permissionService;
    }

    [HttpGet]
    [RequirePermission(PermissionDefinitions.PermissionsModule.View)]
    public async Task<ActionResult<PagedResult<PermissionDto>>> GetAll(
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 10,
        [FromQuery] string? search = null,
        [FromQuery] string? module = null)
    {
        return Ok(await _permissionService.GetAllAsync(page, pageSize, search, module));
    }

    [HttpGet("{id:guid}")]
    [RequirePermission(PermissionDefinitions.PermissionsModule.View)]
    public async Task<ActionResult<PermissionDto>> GetById(Guid id)
    {
        var permission = await _permissionService.GetByIdAsync(id);
        if (permission == null)
            return NotFound();
        return Ok(permission);
    }
}
