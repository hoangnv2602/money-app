using DDD.Common;

namespace DDD.Permissions;

public class PermissionService : IPermissionService
{
    private readonly IPermissionRepository _permissionRepository;
    private readonly ResourceGuard _guard;

    public PermissionService(IPermissionRepository permissionRepository, ResourceGuard guard)
    {
        _permissionRepository = permissionRepository;
        _guard = guard;
    }

    public async Task<PagedResult<PermissionDto>> GetAllAsync(
        int page = 1,
        int pageSize = 10,
        string? search = null,
        string? module = null)
    {
        _guard.EnsureAdmin();

        var result = await _permissionRepository.GetAllAsync(page, pageSize, search, module);

        return new PagedResult<PermissionDto>(
            result.Items.Select(MapToDto).ToList(),
            result.Page,
            result.PageSize,
            result.Total);
    }

    public async Task<PermissionDto?> GetByIdAsync(Guid id)
    {
        _guard.EnsureAdmin();

        var permission = await _permissionRepository.GetByIdAsync(id);
        return permission is null ? null : MapToDto(permission);
    }

    private static PermissionDto MapToDto(Permission permission) => new()
    {
        Id = permission.Id,
        Name = permission.Name,
        DisplayName = permission.DisplayName,
        Module = permission.Module
    };
}
