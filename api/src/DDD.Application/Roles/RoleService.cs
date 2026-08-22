using DDD.Common;
using DDD.Permissions;

namespace DDD.Roles;

public class RoleService : IRoleService
{
    private readonly IRoleRepository _roleRepository;
    private readonly IPermissionRepository _permissionRepository;
    private readonly ResourceGuard _guard;

    public RoleService(
        IRoleRepository roleRepository,
        IPermissionRepository permissionRepository,
        ResourceGuard guard)
    {
        _roleRepository = roleRepository;
        _permissionRepository = permissionRepository;
        _guard = guard;
    }

    public async Task<PagedResult<RoleDto>> GetAllAsync(
        int page = 1,
        int pageSize = 10,
        string? search = null,
        bool? isActive = null)
    {
        var result = await _roleRepository.GetAllAsync(page, pageSize, search, isActive);

        return new PagedResult<RoleDto>(
            result.Items.Select(MapToDto).ToList(),
            result.Page,
            result.PageSize,
            result.Total);
    }

    public async Task<RoleDto?> GetByIdAsync(Guid id)
    {
        var role = await _roleRepository.GetByIdAsync(id);
        return role is null ? null : MapToDto(role);
    }

    public async Task<RoleDto> CreateAsync(CreateRoleRequest request)
    {
        _guard.EnsureAdmin();

        var role = new Role
        {
            Id = Guid.NewGuid(),
            Name = request.Name,
            Description = request.Description,
            Type = NormalizeType(request.Type),
            CreatedAt = DateTime.UtcNow,
            IsActive = true
        };

        // Role loại All vào được mọi chức năng nên không gán permission nào
        role.Permissions = role.IsAllAccess
            ? []
            : await LoadPermissionsAsync(request.PermissionIds);

        await _roleRepository.AddAsync(role);
        return MapToDto(role);
    }

    public async Task<RoleDto> UpdateAsync(Guid id, UpdateRoleRequest request)
    {
        _guard.EnsureAdmin();

        var role = await _roleRepository.GetByIdAsync(id)
            ?? throw new KeyNotFoundException("Không tìm thấy vai trò.");

        if (request.Name != null)
            role.Name = request.Name;
        if (request.Description != null)
            role.Description = request.Description;
        if (request.Type != null)
            role.Type = NormalizeType(request.Type);

        if (role.IsAllAccess)
        {
            role.Permissions = [];
        }
        else if (request.PermissionIds != null)
        {
            role.Permissions = await LoadPermissionsAsync(request.PermissionIds);
        }

        role.UpdatedAt = DateTime.UtcNow;
        await _roleRepository.UpdateAsync(role);
        return MapToDto(role);
    }

    public async Task DeleteAsync(Guid id)
    {
        _guard.EnsureAdmin();
        await _roleRepository.DeleteAsync(id);
    }

    private async Task<List<Permission>> LoadPermissionsAsync(IEnumerable<Guid> permissionIds)
    {
        var permissions = new List<Permission>();
        foreach (var permissionId in permissionIds)
        {
            var permission = await _permissionRepository.GetByIdAsync(permissionId);
            if (permission != null)
            {
                permissions.Add(permission);
            }
        }
        return permissions;
    }

    private static string NormalizeType(string? type) =>
        string.Equals(type, RoleType.All, StringComparison.OrdinalIgnoreCase)
            ? RoleType.All
            : RoleType.Custom;

    private static RoleDto MapToDto(Role role) => new()
    {
        Id = role.Id,
        Name = role.Name,
        Description = role.Description,
        Type = role.Type,
        IsAllAccess = role.IsAllAccess,
        IsActive = role.IsActive,
        Permissions = role.Permissions
            .Select(p => new RolePermissionDto { Id = p.Id, Name = p.Name, Module = p.Module })
            .ToList(),
        CreatedAt = role.CreatedAt,
        UpdatedAt = role.UpdatedAt
    };
}
