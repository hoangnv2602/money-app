using DDD.Domain.Interfaces.Repositories;

namespace DDD.Application.Permission;

public interface IPermissionService
{
    Task<PaginatedResult<PermissionDto>> GetAllAsync(int page = 1, int pageSize = 10, string? search = null, string? module = null);
    Task<PermissionDto?> GetByIdAsync(Guid id);
}
