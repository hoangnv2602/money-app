using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using DDD.Application.Contracts.Common;
using DDD.Application.AdminUser;
using DDD.Domain.Interfaces.Repositories;
using AdminEntity = DDD.Domain.Entities.Admin;

using DDD.Application.Contracts.Authorization;
using DDD.Domain.Authorization;
namespace DDD.HttpApi.Host.Controllers;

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
    {
        var result = await _adminUserService.GetAllAsync(page, pageSize, search, status);
        return Ok(new PagedResult<AdminUserDto>(
            result.Items.Select(MapToDto).ToList(), result.Page, result.PageSize, result.Total));
    }

    [HttpGet("{id:guid}")]


    [RequirePermission(PermissionDefinitions.AdminUsers.View)]
    public async Task<ActionResult<AdminUserDto>> GetById(Guid id)
    {
        var admin = await _adminUserService.GetByIdAsync(id);
        if (admin == null)
            return NotFound();
        return Ok(MapToDto(admin));
    }

    [HttpPost]


    [RequirePermission(PermissionDefinitions.AdminUsers.Create)]
    public async Task<ActionResult<AdminUserDto>> Create([FromBody] CreateAdminUserDto request)
    {
        try
        {
            var admin = await _adminUserService.CreateAsync(request);
            return CreatedAtAction(nameof(GetById), new { id = admin.Id }, MapToDto(admin));
        }
        catch (Exception ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpPut("{id:guid}")]


    [RequirePermission(PermissionDefinitions.AdminUsers.Update)]
    public async Task<ActionResult<AdminUserDto>> Update(Guid id, [FromBody] UpdateAdminUserDto request)
    {
        try
        {
            var admin = await _adminUserService.UpdateAsync(id, request);
            return Ok(MapToDto(admin));
        }
        catch (Exception ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpDelete("{id:guid}")]


    [RequirePermission(PermissionDefinitions.AdminUsers.Delete)]
    public async Task<IActionResult> Delete(Guid id)
    {
        await _adminUserService.DeleteAsync(id);
        return NoContent();
    }

    private static AdminUserDto MapToDto(AdminEntity admin)
    {
        return new AdminUserDto
        {
            Id = admin.Id,
            Email = admin.Email,
            FullName = admin.FullName,
            PhoneNumber = admin.PhoneNumber,
            RoleId = admin.RoleId,
            RoleName = admin.Role?.Name,
            IsActive = admin.IsActive,
            LastLoginAt = admin.LastLoginAt,
            CreatedAt = admin.CreatedAt,
            UpdatedAt = admin.UpdatedAt
        };
    }
}

// DTO for API responses
public class AdminUserDto
{
    public Guid Id { get; set; }
    public string Email { get; set; } = string.Empty;
    public string FullName { get; set; } = string.Empty;
    public string? PhoneNumber { get; set; }
    public Guid? RoleId { get; set; }
    public string? RoleName { get; set; }
    public bool IsActive { get; set; }
    public DateTime? LastLoginAt { get; set; }
    public DateTime CreatedAt { get; set; }
    public DateTime? UpdatedAt { get; set; }
}