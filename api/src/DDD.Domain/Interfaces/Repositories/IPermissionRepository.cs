using DDD.Domain.Entities;

namespace DDD.Domain.Interfaces.Repositories;

public interface IPermissionRepository
{
    Task<Permission?> GetByIdAsync(Guid id);
    Task<Permission?> GetByNameAsync(string name);
    Task<PaginatedResult<Permission>> GetAllAsync(int page = 1, int pageSize = 10, string? search = null, string? module = null);
    Task<IEnumerable<Permission>> GetByModuleAsync(string module);
    Task<Permission> AddAsync(Permission permission);
    Task UpdateAsync(Permission permission);
    Task DeleteAsync(Guid id);
}
