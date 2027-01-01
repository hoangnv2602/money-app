using DDD.Common;
using DDD.EntityFrameworkCore;
using DDD.Roles;
using Microsoft.EntityFrameworkCore;

namespace DDD.AdminUsers;

public class AdminRepository : IAdminRepository
{
    private readonly AppDbContext _context;

    public AdminRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<Admin?> GetByIdAsync(Guid id)
    {
        return await _context.Admins
            .Include(a => a.Role)
            .FirstOrDefaultAsync(a => a.Id == id);
    }

    public async Task<Admin?> GetByEmailAsync(string email)
    {
        return await _context.Admins
            .Include(a => a.Role)
            .FirstOrDefaultAsync(a => a.Email == email);
    }

    public async Task<PaginatedResult<Admin>> GetAllAsync(int page = 1, int pageSize = 10, string? search = null, string? status = null)
    {
        var query = _context.Admins.Include(a => a.Role).AsQueryable();

        // Apply search filter
        if (!string.IsNullOrWhiteSpace(search))
        {
            var searchLower = search.ToLower();
            query = query.Where(a =>
                a.Email.ToLower().Contains(searchLower) ||
                a.FullName.ToLower().Contains(searchLower) ||
                (a.PhoneNumber != null && a.PhoneNumber.Contains(search)));
        }

        // Apply status filter
        if (!string.IsNullOrWhiteSpace(status) && status != "all")
        {
            var isActive = status == "active";
            query = query.Where(a => a.IsActive == isActive);
        }

        var total = await query.CountAsync();

        var items = await query
            .OrderByDescending(a => a.CreatedAt)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync();

        return new PaginatedResult<Admin>
        {
            Items = items,
            Total = total,
            Page = page,
            PageSize = pageSize
        };
    }

    public Task<List<string>> GetEmailsWithPermissionAsync(string permission) =>
        _context.Admins
            .Where(a => a.IsActive && a.Role != null
                && (a.Role.Type == RoleType.All || a.Role.Permissions.Any(p => p.Name == permission)))
            .Select(a => a.Email)
            .ToListAsync();

    public async Task<Admin> AddAsync(Admin admin)
    {
        _context.Admins.Add(admin);
        await _context.SaveChangesAsync();
        return admin;
    }

    public async Task UpdateAsync(Admin admin)
    {
        _context.Admins.Update(admin);
        await _context.SaveChangesAsync();
    }

    public async Task DeleteAsync(Guid id)
    {
        var admin = await GetByIdAsync(id);
        if (admin != null)
        {
            _context.Admins.Remove(admin);
            await _context.SaveChangesAsync();
        }
    }
}
