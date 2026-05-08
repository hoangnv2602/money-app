using Api.Src.Domain.Entities;
using Api.Src.Domain.Interfaces.Repositories;
using Api.Src.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;

namespace Api.Src.EntityFrameworkCore.Repositories;

public class RoleRepository : IRoleRepository
{
    private readonly AppDbContext _context;

    public RoleRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<global::Api.Src.Domain.Entities.Role?> GetByIdAsync(int id, CancellationToken ct = default)
    {
        return await _context.Roles
            .Include(r => r.RolePermissions)
            .ThenInclude(rp => rp.Permission)
            .FirstOrDefaultAsync(r => r.Id == id, ct);
    }

    public async Task<global::Api.Src.Domain.Entities.Role?> GetByCodeAsync(string code, CancellationToken ct = default)
    {
        return await _context.Roles
            .Include(r => r.RolePermissions)
            .ThenInclude(rp => rp.Permission)
            .FirstOrDefaultAsync(r => r.Code == code, ct);
    }

    public async Task<IEnumerable<global::Api.Src.Domain.Entities.Role>> GetAllAsync(bool? isActive = null, CancellationToken ct = default)
    {
        var query = _context.Roles.AsQueryable();
        
        if (isActive.HasValue)
        {
            query = query.Where(r => r.IsActive == isActive.Value);
        }
        
        return await query
            .OrderBy(r => r.Name)
            .ToListAsync(ct);
    }

    public async Task<IEnumerable<global::Api.Src.Domain.Entities.Role>> GetByAdminIdAsync(int adminId, CancellationToken ct = default)
    {
        return await _context.AdminRoles
            .Where(ar => ar.AdminId == adminId)
            .Select(ar => ar.Role)
            .ToListAsync(ct);
    }

    public async Task<global::Api.Src.Domain.Entities.Role?> GetDefaultRoleAsync(CancellationToken ct = default)
    {
        return await _context.Roles
            .Include(r => r.RolePermissions)
            .ThenInclude(rp => rp.Permission)
            .FirstOrDefaultAsync(r => r.IsDefault, ct);
    }

    public async Task<global::Api.Src.Domain.Entities.Role> AddAsync(global::Api.Src.Domain.Entities.Role role, CancellationToken ct = default)
    {
        var entry = await _context.Roles.AddAsync(role, ct);
        return entry.Entity;
    }

    public Task UpdateAsync(global::Api.Src.Domain.Entities.Role role, CancellationToken ct = default)
    {
        _context.Roles.Update(role);
        return Task.CompletedTask;
    }

    public async Task DeleteAsync(int id, CancellationToken ct = default)
    {
        var role = new global::Api.Src.Domain.Entities.Role { Id = id };
        _context.Roles.Remove(role);
    }

    public async Task AddAdminRoleAsync(int adminId, int roleId, CancellationToken ct = default)
    {
        var exists = await _context.AdminRoles
            .AnyAsync(ar => ar.AdminId == adminId && ar.RoleId == roleId, ct);
        
        if (!exists)
        {
            await _context.AdminRoles.AddAsync(new AdminRole
            {
                AdminId = adminId,
                RoleId = roleId,
                CreationTime = DateTime.UtcNow
            }, ct);
        }
    }

    public async Task RemoveAdminRoleAsync(int adminId, int roleId, CancellationToken ct = default)
    {
        var adminRole = await _context.AdminRoles
            .FirstOrDefaultAsync(ar => ar.AdminId == adminId && ar.RoleId == roleId, ct);
        
        if (adminRole != null)
        {
            _context.AdminRoles.Remove(adminRole);
        }
    }

    public async Task SetAdminRolesAsync(int adminId, IEnumerable<int> roleIds, CancellationToken ct = default)
    {
        // Remove all existing roles
        var existingRoles = await _context.AdminRoles
            .Where(ar => ar.AdminId == adminId)
            .ToListAsync(ct);
        
        _context.AdminRoles.RemoveRange(existingRoles);
        
        // Add new roles
        foreach (var roleId in roleIds)
        {
            await _context.AdminRoles.AddAsync(new AdminRole
            {
                AdminId = adminId,
                RoleId = roleId,
                CreationTime = DateTime.UtcNow
            }, ct);
        }
    }
}