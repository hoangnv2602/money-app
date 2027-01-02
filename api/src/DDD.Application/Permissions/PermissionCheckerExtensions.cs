using DDD.Abstractions;
using DDD.Roles;

namespace DDD.Permissions;

public static class PermissionCheckerExtensions
{
    public static Task EnsureCanManageAsync(this IPermissionChecker checker, Role role) =>
        checker.EnsureCanManageAsync(role.IsAllAccess, role.Permissions.Select(p => p.Name));
}
