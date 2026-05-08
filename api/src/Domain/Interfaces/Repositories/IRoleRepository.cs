using Api.Src.Domain.Interfaces.Repositories;
using Api.Src.Domain.Entities;

namespace Api.Src.Domain.Interfaces.Repositories;

public interface IRoleRepository
{
    Task<Role?> GetByIdAsync(int id, CancellationToken ct = default);
    Task<Role?> GetByCodeAsync(string code, CancellationToken ct = default);
    Task<IEnumerable<Role>> GetAllAsync(bool? isActive = null, CancellationToken ct = default);
    Task<IEnumerable<Role>> GetByAdminIdAsync(int adminId, CancellationToken ct = default);
    Task<Role?> GetDefaultRoleAsync(CancellationToken ct = default);
    Task<Role> AddAsync(Role role, CancellationToken ct = default);
    Task UpdateAsync(Role role, CancellationToken ct = default);
    Task DeleteAsync(int id, CancellationToken ct = default);
    Task AddAdminRoleAsync(int adminId, int roleId, CancellationToken ct = default);
    Task RemoveAdminRoleAsync(int adminId, int roleId, CancellationToken ct = default);
    Task SetAdminRolesAsync(int adminId, IEnumerable<int> roleIds, CancellationToken ct = default);
}