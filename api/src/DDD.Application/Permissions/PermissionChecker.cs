using DDD.Abstractions;
using DDD.AdminUsers;
using DDD.Common;
using DDD.Exceptions;
using DDD.Roles;

namespace DDD.Permissions;

public class PermissionChecker : IPermissionChecker
{
    private readonly ICurrentUser _currentUser;
    private readonly IAdminRepository _adminRepository;
    private readonly IRoleRepository _roleRepository;

    public PermissionChecker(
        ICurrentUser currentUser,
        IAdminRepository adminRepository,
        IRoleRepository roleRepository)
    {
        _currentUser = currentUser;
        _adminRepository = adminRepository;
        _roleRepository = roleRepository;
    }

    public async Task<bool> HasPermissionAsync(string permission, CancellationToken cancellationToken = default)
    {
        var role = await GetActiveRoleAsync();

        // Vai trò toàn quyền: không cần gán permission
        return role != null && (role.IsAllAccess || role.Permissions.Any(p => p.Name == permission));
    }

    public async Task<bool> HasFullAccessAsync() => await GetActiveRoleAsync() is { IsAllAccess: true };

    public async Task EnsureCanManageAsync(bool isAllAccess, IEnumerable<string> permissions)
    {
        var mine = await GetActiveRoleAsync();
        if (mine is { IsAllAccess: true }) return;

        var held = mine?.Permissions.Select(p => p.Name).ToHashSet() ?? [];
        if (isAllAccess || permissions.Any(name => !held.Contains(name)))
            throw new ForbiddenAccessException("Vai trò này có quyền mà bạn không có, nên bạn không gán hay sửa được.");
    }

    private async Task<Role?> GetActiveRoleAsync()
    {
        // Quyền chỉ áp dụng cho tài khoản admin; customer đi lối ResourceGuard.
        if (!_currentUser.IsAdmin || _currentUser.UserId is not { } adminId)
            return null;

        var admin = await _adminRepository.GetByIdAsync(adminId);
        if (admin is not { IsActive: true } || admin.RoleId is not { } roleId)
            return null;

        return await _roleRepository.GetByIdAsync(roleId) is { IsActive: true } role ? role : null;
    }
}
