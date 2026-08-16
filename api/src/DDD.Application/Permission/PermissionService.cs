using DDD.Application.Common;
using DDD.Domain.Interfaces.Repositories;

namespace DDD.Application.Permission;

public class PermissionDto
{
    public Guid Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string DisplayName { get; set; } = string.Empty;
    public string Module { get; set; } = string.Empty;
}

/// <summary>
/// Chỉ đọc. Danh sách quyền do lập trình viên khai trong PermissionDefinitions và
/// seeder ghi vào DB — web admin không tạo/sửa/xoá quyền.
/// </summary>
public class PermissionService : IPermissionService
{
    private readonly IPermissionRepository _permissionRepository;
    private readonly ResourceGuard _guard;

    public PermissionService(IPermissionRepository permissionRepository, ResourceGuard guard)
    {
        _permissionRepository = permissionRepository;
        _guard = guard;
    }

    public async Task<PaginatedResult<PermissionDto>> GetAllAsync(int page = 1, int pageSize = 10, string? search = null, string? module = null)
    {
        _guard.EnsureAdmin();

        var result = await _permissionRepository.GetAllAsync(page, pageSize, search, module);
        return new PaginatedResult<PermissionDto>
        {
            Items = result.Items.Select(MapToDto).ToList(),
            Total = result.Total,
            Page = result.Page,
            PageSize = result.PageSize
        };
    }

    public async Task<PermissionDto?> GetByIdAsync(Guid id)
    {
        _guard.EnsureAdmin();

        var permission = await _permissionRepository.GetByIdAsync(id);
        return permission == null ? null : MapToDto(permission);
    }

    private static PermissionDto MapToDto(Domain.Entities.Permission permission) => new()
    {
        Id = permission.Id,
        Name = permission.Name,
        DisplayName = permission.DisplayName,
        Module = permission.Module
    };
}
