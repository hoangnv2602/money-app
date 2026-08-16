using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using DDD.Domain.Entities;
using DDD.Domain.Interfaces.Repositories;
using PermissionEntity = DDD.Domain.Entities.Permission;
using RoleEntity = DDD.Domain.Entities.Role;

namespace DDD.Application.Role;

public interface IRoleService
{
    Task<PaginatedResult<RoleEntity>> GetAllAsync(int page = 1, int pageSize = 10, string? search = null, bool? isActive = null);
    Task<RoleEntity?> GetByIdAsync(Guid id);
    Task<RoleEntity> CreateAsync(CreateRoleDto dto);
    Task<RoleEntity> UpdateAsync(Guid id, UpdateRoleDto dto);
    Task DeleteAsync(Guid id);
}
