using DDD.Application.Common;
using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using DDD.Domain.Entities;
using DDD.Domain.Interfaces.Repositories;
using PermissionEntity = DDD.Domain.Entities.Permission;
using RoleEntity = DDD.Domain.Entities.Role;

namespace DDD.Application.Role;

public class RoleService : IRoleService
{
    private readonly IRoleRepository _roleRepository;
    private readonly IPermissionRepository _permissionRepository;
    private readonly ResourceGuard _guard;

    public RoleService(
        IRoleRepository roleRepository,
        IPermissionRepository permissionRepository,
        ResourceGuard guard)
    {
        _roleRepository = roleRepository;
        _permissionRepository = permissionRepository;
        _guard = guard;
    }

    public async Task<PaginatedResult<RoleEntity>> GetAllAsync(int page = 1, int pageSize = 10, string? search = null, bool? isActive = null)
    {
        return await _roleRepository.GetAllAsync(page, pageSize, search, isActive);
    }

    public async Task<RoleEntity?> GetByIdAsync(Guid id)
    {
        return await _roleRepository.GetByIdAsync(id);
    }

    public async Task<RoleEntity> CreateAsync(CreateRoleDto dto)
    {
        _guard.EnsureAdmin();

        var role = new RoleEntity
        {
            Id = Guid.NewGuid(),
            Name = dto.Name,
            Description = dto.Description,
            Type = NormalizeType(dto.Type),
            CreatedAt = DateTime.UtcNow,
            IsActive = true
        };

        // Role loại All vào được mọi chức năng nên không gán permission nào
        role.Permissions = role.IsAllAccess
            ? []
            : await LoadPermissionsAsync(dto.PermissionIds);

        await _roleRepository.AddAsync(role);
        return role;
    }

    public async Task<RoleEntity> UpdateAsync(Guid id, UpdateRoleDto dto)
    {
        _guard.EnsureAdmin();

        var role = await _roleRepository.GetByIdAsync(id)
            ?? throw new KeyNotFoundException("Role not found");

        if (dto.Name != null)
            role.Name = dto.Name;
        if (dto.Description != null)
            role.Description = dto.Description;
        if (dto.Type != null)
            role.Type = NormalizeType(dto.Type);

        if (role.IsAllAccess)
        {
            role.Permissions = [];
        }
        else if (dto.PermissionIds != null)
        {
            role.Permissions = await LoadPermissionsAsync(dto.PermissionIds);
        }

        role.UpdatedAt = DateTime.UtcNow;
        await _roleRepository.UpdateAsync(role);
        return role;
    }

    public async Task DeleteAsync(Guid id)
    {
        _guard.EnsureAdmin();
        await _roleRepository.DeleteAsync(id);
    }

    private async Task<List<PermissionEntity>> LoadPermissionsAsync(IEnumerable<Guid> permissionIds)
    {
        var permissions = new List<PermissionEntity>();
        foreach (var permissionId in permissionIds)
        {
            var permission = await _permissionRepository.GetByIdAsync(permissionId);
            if (permission != null)
            {
                permissions.Add(permission);
            }
        }
        return permissions;
    }

    private static string NormalizeType(string? type) =>
        string.Equals(type, RoleType.All, StringComparison.OrdinalIgnoreCase)
            ? RoleType.All
            : RoleType.Custom;
}

public class CreateRoleDto
{
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }

    /// <summary>RoleType.All (toàn quyền) hoặc RoleType.Custom (theo permission được gán).</summary>
    public string Type { get; set; } = RoleType.Custom;

    public List<Guid> PermissionIds { get; set; } = new();
}

public class UpdateRoleDto
{
    public string? Name { get; set; }
    public string? Description { get; set; }
    public string? Type { get; set; }
    public List<Guid>? PermissionIds { get; set; }
}