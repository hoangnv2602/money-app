using DDD.Authorization;
using DDD.Common;
using DDD.Permissions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace DDD.AdminUsers;

[ApiController]
[Route("api/admin-users")]
[Authorize]
public class AdminUserController : ControllerBase
{
    private readonly IAdminUserService _adminUserService;

    public AdminUserController(IAdminUserService adminUserService)
    {
        _adminUserService = adminUserService;
    }

    [HttpGet]
    [RequirePermission(PermissionDefinitions.AdminUsers.View)]
    public async Task<ActionResult<PagedResult<AdminUserDto>>> GetAll(
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 10,
        [FromQuery] string? search = null,
        [FromQuery] string? status = null)
        => Ok(await _adminUserService.GetAllAsync(page, pageSize, search, status));

    [HttpGet("{id:guid}")]
    [RequirePermission(PermissionDefinitions.AdminUsers.View)]
    public async Task<ActionResult<AdminUserDto>> GetById(Guid id)
    {
        var admin = await _adminUserService.GetByIdAsync(id);
        return admin is null ? NotFound() : Ok(admin);
    }

    // Không bọc try/catch: middleware ánh xạ ArgumentException thành 400 và
    // KeyNotFoundException thành 404, đúng theo giao kèo lỗi của API.
    [HttpPost]
    [RequirePermission(PermissionDefinitions.AdminUsers.Create)]
    public async Task<ActionResult<AdminUserDto>> Create([FromBody] CreateAdminUserRequest request)
    {
        var admin = await _adminUserService.CreateAsync(request);
        return CreatedAtAction(nameof(GetById), new { id = admin.Id }, admin);
    }

    [HttpPut("{id:guid}")]
    [RequirePermission(PermissionDefinitions.AdminUsers.Update)]
    public async Task<ActionResult<AdminUserDto>> Update(
        Guid id,
        [FromBody] UpdateAdminUserRequest request)
        => Ok(await _adminUserService.UpdateAsync(id, request));

    [HttpDelete("{id:guid}")]
    [RequirePermission(PermissionDefinitions.AdminUsers.Delete)]
    public async Task<IActionResult> Delete(Guid id)
    {
        await _adminUserService.DeleteAsync(id);
        return NoContent();
    }
}
