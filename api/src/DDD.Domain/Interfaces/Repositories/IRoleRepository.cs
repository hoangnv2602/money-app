using DDD.Domain.Entities;

namespace DDD.Domain.Interfaces.Repositories;

public interface IRoleRepository
{
    Task<Role?> GetByIdAsync(Guid id);
    Task<Role?> GetByNameAsync(string name);
    Task<PaginatedResult<Role>> GetAllAsync(int page = 1, int pageSize = 10, string? search = null, bool? isActive = null);
    Task<Role> AddAsync(Role role);
    Task UpdateAsync(Role role);
    Task DeleteAsync(Guid id);
}
