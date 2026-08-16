using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using DDD.Application.Contracts.Authorization;
using DDD.Application.Contracts.Common;
using DDD.Application.Permission;
using DDD.Domain.Authorization;

namespace DDD.HttpApi.Host.Controllers;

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
        var result = await _permissionService.GetAllAsync(page, pageSize, search, module);
        return Ok(new PagedResult<PermissionDto>(
            result.Items.ToList(),
            result.Page,
            result.PageSize,
            result.Total));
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
