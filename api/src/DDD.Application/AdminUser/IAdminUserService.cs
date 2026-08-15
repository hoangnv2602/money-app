using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using DDD.Domain.Entities;
using DDD.Domain.Interfaces.Repositories;
using DDD.Application.Contracts.Abstractions.Infrastructure;
using AdminEntity = DDD.Domain.Entities.Admin;

namespace DDD.Application.AdminUser;

public interface IAdminUserService
{
    Task<PaginatedResult<AdminEntity>> GetAllAsync(int page = 1, int pageSize = 10, string? search = null, string? status = null);
    Task<AdminEntity?> GetByIdAsync(Guid id);
    Task<AdminEntity> CreateAsync(CreateAdminUserDto dto);
    Task<AdminEntity> UpdateAsync(Guid id, UpdateAdminUserDto dto);
    Task DeleteAsync(Guid id);
}
