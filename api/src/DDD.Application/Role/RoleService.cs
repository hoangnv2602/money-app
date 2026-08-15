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

    public RoleService(IRoleRepository roleRepository, IPermissionRepository permissionRepository)
    {
        _roleRepository = roleRepository;
        _permissionRepository = permissionRepository;
    }

    public async Task<IEnumerable<RoleEntity>> GetAllAsync()
    {
        return await _roleRepository.GetAllAsync();
    }

    public async Task<RoleEntity?> GetByIdAsync(Guid id)
    {
        return await _roleRepository.GetByIdAsync(id);
    }

    public async Task<RoleEntity> CreateAsync(CreateRoleDto dto)
    {
        var role = new RoleEntity
        {
            Id = Guid.NewGuid(),
            Name = dto.Name,
            Description = dto.Description,
            CreatedAt = DateTime.UtcNow,
            IsActive = true
        };

        // Load permissions
        var permissions = new List<PermissionEntity>();
        foreach (var permId in dto.PermissionIds)
        {
            var permission = await _permissionRepository.GetByIdAsync(permId);
            if (permission != null)
            {
                permissions.Add(permission);
            }
        }
        role.Permissions = permissions;

        await _roleRepository.AddAsync(role);
        return role;
    }

    public async Task<RoleEntity> UpdateAsync(Guid id, UpdateRoleDto dto)
    {
        var role = await _roleRepository.GetByIdAsync(id);
        if (role == null)
            throw new Exception("Role not found");

        if (dto.Name != null)
            role.Name = dto.Name;
        if (dto.Description != null)
            role.Description = dto.Description;

        if (dto.PermissionIds != null)
        {
            var permissions = new List<PermissionEntity>();
            foreach (var permId in dto.PermissionIds)
            {
                var permission = await _permissionRepository.GetByIdAsync(permId);
                if (permission != null)
                {
                    permissions.Add(permission);
                }
            }
            role.Permissions = permissions;
        }

        role.UpdatedAt = DateTime.UtcNow;
        await _roleRepository.UpdateAsync(role);
        return role;
    }

    public async Task DeleteAsync(Guid id)
    {
        await _roleRepository.DeleteAsync(id);
    }
}

public class CreateRoleDto
{
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public List<Guid> PermissionIds { get; set; } = new();
}

public class UpdateRoleDto
{
    public string? Name { get; set; }
    public string? Description { get; set; }
    public List<Guid>? PermissionIds { get; set; }
}