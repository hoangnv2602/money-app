using DDD.Common;

namespace DDD.Roles;

public interface IRoleService
{
    Task<PagedResult<RoleDto>> GetAllAsync(
        int page = 1,
        int pageSize = 10,
        string? search = null,
        bool? isActive = null);

    Task<RoleDto?> GetByIdAsync(Guid id);

    Task<RoleDto> CreateAsync(CreateRoleRequest request);

    /// <exception cref="KeyNotFoundException">Không có vai trò nào với id này.</exception>
    Task<RoleDto> UpdateAsync(Guid id, UpdateRoleRequest request);

    Task DeleteAsync(Guid id);
}
