using DDD.AdminUsers;
using DDD.EntityFrameworkCore;
using DDD.Roles;
using Microsoft.EntityFrameworkCore;

namespace DDD.EntityFrameworkCore.Seeders;

/// <summary>
/// Đảm bảo luôn tồn tại một vai trò toàn quyền để không bao giờ khoá chết chính mình
/// ra khỏi web admin. Vai trò loại All không cần gán permission.
/// </summary>
public class RoleSeeder
{
    public const string SuperAdminRoleName = "Super Admin";

    private readonly AppDbContext _context;

    public RoleSeeder(AppDbContext context)
    {
        _context = context;
    }

    public async Task<Role> SeedSuperAdminAsync(CancellationToken cancellationToken = default)
    {
        var role = await _context.Roles
            .FirstOrDefaultAsync(r => r.Name == SuperAdminRoleName, cancellationToken);

        if (role == null)
        {
            role = new Role
            {
                Name = SuperAdminRoleName,
                Description = "Toàn quyền hệ thống",
                Type = RoleType.All,
                IsActive = true
            };
            _context.Roles.Add(role);
        }
        else if (role.Type != RoleType.All || !role.IsActive)
        {
            role.Type = RoleType.All;
            role.IsActive = true;
            role.UpdatedAt = DateTime.UtcNow;
        }

        await _context.SaveChangesAsync(cancellationToken);
        return role;
    }

    /// <summary>Gán vai trò toàn quyền cho các admin chưa có vai trò nào.</summary>
    public async Task<int> AssignSuperAdminToOrphanAdminsAsync(Guid roleId, CancellationToken cancellationToken = default)
    {
        return await _context.Admins
            .Where(a => a.RoleId == null)
            .ExecuteUpdateAsync(setters => setters.SetProperty(a => a.RoleId, roleId), cancellationToken);
    }
}
