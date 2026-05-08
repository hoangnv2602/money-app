using Api.Src.Domain.Entities;
using Api.Src.Domain.Interfaces.Repositories;
using Api.Src.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;

namespace Api.Src.EntityFrameworkCore.Repositories;

public class AdminRepository : IAdminRepository
{
    private readonly AppDbContext _context;

    public AdminRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<global::Api.Src.Domain.Entities.Admin?> GetByIdAsync(int id, CancellationToken ct = default)
    {
        return await _context.Admins
            .Include(a => a.AdminRoles)
            .ThenInclude(ar => ar.Role)
            .FirstOrDefaultAsync(a => a.Id == id, ct);
    }

    public async Task<global::Api.Src.Domain.Entities.Admin?> GetByEmailAsync(string email, CancellationToken ct = default)
    {
        return await _context.Admins
            .FirstOrDefaultAsync(a => a.Email.ToLower() == email.ToLower(), ct);
    }

    public async Task<global::Api.Src.Domain.Entities.Admin?> GetByPhoneNumberAsync(string phoneNumber, CancellationToken ct = default)
    {
        return await _context.Admins
            .FirstOrDefaultAsync(a => a.PhoneNumber == phoneNumber, ct);
    }

    public async Task<global::Api.Src.Domain.Entities.Admin?> GetByEmailVerificationTokenAsync(string token, CancellationToken ct = default)
    {
        return await _context.Admins
            .FirstOrDefaultAsync(a => a.EmailVerificationToken == token 
                && a.EmailVerificationTokenExpiry > DateTime.UtcNow, ct);
    }

    public async Task<global::Api.Src.Domain.Entities.Admin?> GetByPasswordResetTokenAsync(string token, CancellationToken ct = default)
    {
        return await _context.Admins
            .FirstOrDefaultAsync(a => a.PasswordResetToken == token 
                && a.PasswordResetTokenExpiry > DateTime.UtcNow, ct);
    }

    public async Task<(IEnumerable<global::Api.Src.Domain.Entities.Admin> Admins, int Total)> GetAllAsync(
        int page, int pageSize, string? search, CancellationToken ct = default)
    {
        var query = _context.Admins.AsQueryable();
        
        if (!string.IsNullOrWhiteSpace(search))
        {
            var searchLower = search.ToLower();
            query = query.Where(a => 
                a.FullName.ToLower().Contains(searchLower) || 
                a.Email.ToLower().Contains(searchLower));
        }
        
        var total = await query.CountAsync(ct);
        
        var admins = await query
            .Include(a => a.AdminRoles)
            .OrderByDescending(a => a.CreationTime)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync(ct);
        
        return (admins, total);
    }

    public async Task<int> GetCountAsync(string? search, CancellationToken ct = default)
    {
        var query = _context.Admins.AsQueryable();
        
        if (!string.IsNullOrWhiteSpace(search))
        {
            var searchLower = search.ToLower();
            query = query.Where(a => 
                a.FullName.ToLower().Contains(searchLower) || 
                a.Email.ToLower().Contains(searchLower));
        }
        
        return await query.CountAsync(ct);
    }

    public async Task<global::Api.Src.Domain.Entities.Admin> AddAsync(global::Api.Src.Domain.Entities.Admin admin, CancellationToken ct = default)
    {
        var entry = await _context.Admins.AddAsync(admin, ct);
        await _context.SaveChangesAsync(ct);
        return entry.Entity;
    }

    public Task UpdateAsync(global::Api.Src.Domain.Entities.Admin admin, CancellationToken ct = default)
    {
        _context.Admins.Update(admin);
        return Task.CompletedTask;
    }

    public async Task DeleteAsync(int id, CancellationToken ct = default)
    {
        var admin = new global::Api.Src.Domain.Entities.Admin { Id = id };
        _context.Admins.Remove(admin);
    }

    public async Task<bool> EmailExistsAsync(string email, CancellationToken ct = default)
    {
        return await _context.Admins
            .AnyAsync(a => a.Email.ToLower() == email.ToLower(), ct);
    }

    public async Task<IEnumerable<string>> GetPermissionCodesAsync(int adminId, CancellationToken ct = default)
    {
        return await _context.AdminRoles
            .Where(ar => ar.AdminId == adminId)
            .SelectMany(ar => ar.Role.RolePermissions)
            .Select(rp => rp.Permission.Code)
            .Distinct()
            .ToListAsync(ct);
    }
}