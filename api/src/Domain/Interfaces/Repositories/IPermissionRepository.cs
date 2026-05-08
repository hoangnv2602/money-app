using Api.Src.Domain.Interfaces.Repositories;
using Api.Src.Domain.Entities;

namespace Api.Src.Domain.Interfaces.Repositories;

public interface IPermissionRepository
{
    Task<Permission?> GetByIdAsync(int id, CancellationToken ct = default);
    Task<Permission?> GetByCodeAsync(string code, CancellationToken ct = default);
    Task<IEnumerable<Permission>> GetAllAsync(CancellationToken ct = default);
    Task<IEnumerable<Permission>> GetByRoleIdAsync(int roleId, CancellationToken ct = default);
    Task<IEnumerable<Permission>> GetByAdminIdAsync(int adminId, CancellationToken ct = default);
    Task<IEnumerable<Permission>> GetByCategoryAsync(string category, CancellationToken ct = default);
    Task<IEnumerable<string>> GetCategoriesAsync(CancellationToken ct = default);
    Task<Permission> AddAsync(Permission permission, CancellationToken ct = default);
    Task UpdateAsync(Permission permission, CancellationToken ct = default);
    Task DeleteAsync(int id, CancellationToken ct = default);
    Task AddRolePermissionAsync(int roleId, int permissionId, CancellationToken ct = default);
    Task RemoveRolePermissionAsync(int roleId, int permissionId, CancellationToken ct = default);
}