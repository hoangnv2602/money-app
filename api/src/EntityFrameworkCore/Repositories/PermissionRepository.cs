using Api.Src.Domain.Entities;
using Api.Src.Domain.Interfaces.Repositories;
using Api.Src.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;

namespace Api.Src.EntityFrameworkCore.Repositories;

public class PermissionRepository : IPermissionRepository
{
    private readonly AppDbContext _context;

    public PermissionRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<global::Api.Src.Domain.Entities.Permission?> GetByIdAsync(int id, CancellationToken ct = default)
    {
        return await _context.Permissions.FindAsync(new object[] { id }, ct);
    }

    public async Task<global::Api.Src.Domain.Entities.Permission?> GetByCodeAsync(string code, CancellationToken ct = default)
    {
        return await _context.Permissions
            .FirstOrDefaultAsync(p => p.Code == code, ct);
    }

    public async Task<IEnumerable<global::Api.Src.Domain.Entities.Permission>> GetAllAsync(CancellationToken ct = default)
    {
        return await _context.Permissions
            .OrderBy(p => p.Category)
            .ThenBy(p => p.Name)
            .ToListAsync(ct);
    }

    public async Task<IEnumerable<global::Api.Src.Domain.Entities.Permission>> GetByRoleIdAsync(int roleId, CancellationToken ct = default)
    {
        return await _context.RolePermissions
            .Where(rp => rp.RoleId == roleId)
            .Include(rp => rp.Permission)
            .Select(rp => rp.Permission)
            .ToListAsync(ct);
    }

    public async Task<IEnumerable<global::Api.Src.Domain.Entities.Permission>> GetByAdminIdAsync(int adminId, CancellationToken ct = default)
    {
        return await _context.AdminRoles
            .Where(ar => ar.AdminId == adminId)
            .SelectMany(ar => ar.Role.RolePermissions)
            .Select(rp => rp.Permission)
            .Distinct()
            .ToListAsync(ct);
    }

    public async Task<IEnumerable<global::Api.Src.Domain.Entities.Permission>> GetByCategoryAsync(string category, CancellationToken ct = default)
    {
        return await _context.Permissions
            .Where(p => p.Category == category)
            .OrderBy(p => p.Name)
            .ToListAsync(ct);
    }

    public async Task<IEnumerable<string>> GetCategoriesAsync(CancellationToken ct = default)
    {
        return await _context.Permissions
            .Select(p => p.Category)
            .Distinct()
            .OrderBy(c => c)
            .ToListAsync(ct);
    }

    public async Task<global::Api.Src.Domain.Entities.Permission> AddAsync(global::Api.Src.Domain.Entities.Permission permission, CancellationToken ct = default)
    {
        var entry = await _context.Permissions.AddAsync(permission, ct);
        return entry.Entity;
    }

    public Task UpdateAsync(global::Api.Src.Domain.Entities.Permission permission, CancellationToken ct = default)
    {
        _context.Permissions.Update(permission);
        return Task.CompletedTask;
    }

    public async Task DeleteAsync(int id, CancellationToken ct = default)
    {
        var permission = new global::Api.Src.Domain.Entities.Permission { Id = id };
        _context.Permissions.Remove(permission);
    }

    public async Task AddRolePermissionAsync(int roleId, int permissionId, CancellationToken ct = default)
    {
        var exists = await _context.RolePermissions
            .AnyAsync(rp => rp.RoleId == roleId && rp.PermissionId == permissionId, ct);
        
        if (!exists)
        {
            await _context.RolePermissions.AddAsync(new RolePermission
            {
                RoleId = roleId,
                PermissionId = permissionId,
                CreationTime = DateTime.UtcNow
            }, ct);
        }
    }

    public async Task RemoveRolePermissionAsync(int roleId, int permissionId, CancellationToken ct = default)
    {
        var rolePermission = await _context.RolePermissions
            .FirstOrDefaultAsync(rp => rp.RoleId == roleId && rp.PermissionId == permissionId, ct);
        
        if (rolePermission != null)
        {
            _context.RolePermissions.Remove(rolePermission);
        }
    }
}