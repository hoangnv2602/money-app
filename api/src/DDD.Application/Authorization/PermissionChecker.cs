using DDD.Application.Contracts.Abstractions;
using DDD.Domain.Interfaces.Repositories;

namespace DDD.Application.Authorization;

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
        // Quyền chỉ áp dụng cho tài khoản admin; customer đi lối ResourceGuard.
        if (!_currentUser.IsAdmin || _currentUser.UserId is not { } adminId)
            return false;

        var admin = await _adminRepository.GetByIdAsync(adminId);
        if (admin is not { IsActive: true } || admin.RoleId is not { } roleId)
            return false;

        var role = await _roleRepository.GetByIdAsync(roleId);
        if (role is not { IsActive: true })
            return false;

        // Vai trò toàn quyền: không cần gán permission
        if (role.IsAllAccess)
            return true;

        return role.Permissions.Any(p => p.Name == permission);
    }
}
