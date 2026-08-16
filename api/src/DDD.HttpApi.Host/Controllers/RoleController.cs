using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using DDD.Application.Role;
using RoleEntity = DDD.Domain.Entities.Role;
using PermissionEntity = DDD.Domain.Entities.Permission;
using DDD.Domain.Entities;

using DDD.Application.Contracts.Authorization;
using DDD.Application.Contracts.Common;
using DDD.Domain.Authorization;
using DDD.Domain.Interfaces.Repositories;
namespace DDD.HttpApi.Host.Controllers;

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

        var result = await _roleService.GetAllAsync(page, pageSize, search, activeFilter);
        return Ok(new PagedResult<RoleDto>(
            result.Items.Select(MapToDto).ToList(),
            result.Page,
            result.PageSize,
            result.Total));
    }

    [HttpGet("{id:guid}")]
    [RequirePermission(PermissionDefinitions.Roles.View)]
    public async Task<ActionResult<RoleDto>> GetById(Guid id)
    {
        var role = await _roleService.GetByIdAsync(id);
        if (role == null)
            return NotFound();
        return Ok(MapToDto(role));
    }

    [HttpPost]
    [RequirePermission(PermissionDefinitions.Roles.Create)]
    public async Task<ActionResult<RoleDto>> Create([FromBody] CreateRoleDto request)
    {
        var role = await _roleService.CreateAsync(request);
        return CreatedAtAction(nameof(GetById), new { id = role.Id }, MapToDto(role));
    }

    [HttpPut("{id:guid}")]
    [RequirePermission(PermissionDefinitions.Roles.Update)]
    public async Task<ActionResult<RoleDto>> Update(Guid id, [FromBody] UpdateRoleDto request)
    {
        try
        {
            var role = await _roleService.UpdateAsync(id, request);
            return Ok(MapToDto(role));
        }
        catch (Exception)
        {
            return NotFound();
        }
    }

    [HttpDelete("{id:guid}")]
    [RequirePermission(PermissionDefinitions.Roles.Delete)]
    public async Task<IActionResult> Delete(Guid id)
    {
        await _roleService.DeleteAsync(id);
        return NoContent();
    }

    private static RoleDto MapToDto(RoleEntity role)
    {
        return new RoleDto
        {
            Id = role.Id,
            Name = role.Name,
            Description = role.Description,
            Type = role.Type,
            IsAllAccess = role.IsAllAccess,
            IsActive = role.IsActive,
            Permissions = role.Permissions.Select(p => new RolePermissionDto
            {
                Id = p.Id,
                Name = p.Name,
                Module = p.Module
            }).ToList(),
            CreatedAt = role.CreatedAt,
            UpdatedAt = role.UpdatedAt
        };
    }
}

// DTO for API responses
public class RoleDto
{
    public Guid Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }

    /// <summary>RoleType.All hoặc RoleType.Custom — UI dùng để phân biệt vai trò toàn quyền.</summary>
    public string Type { get; set; } = RoleType.Custom;

    /// <summary>Tiện ích cho UI — suy ra từ <see cref="Type"/>.</summary>
    public bool IsAllAccess { get; set; }

    public bool IsActive { get; set; }
    public List<RolePermissionDto> Permissions { get; set; } = new();
    public DateTime CreatedAt { get; set; }
    public DateTime? UpdatedAt { get; set; }
}

public class RolePermissionDto
{
    public Guid Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string Module { get; set; } = string.Empty;
}