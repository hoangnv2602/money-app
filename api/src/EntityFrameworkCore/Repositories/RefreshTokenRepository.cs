using Api.Src.Domain.Entities;
using Api.Src.Domain.Interfaces.Repositories;
using Api.Src.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;

namespace Api.Src.EntityFrameworkCore.Repositories;

public class RefreshTokenRepository : IRefreshTokenRepository
{
    private readonly AppDbContext _context;

    public RefreshTokenRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<RefreshToken?> GetByTokenAsync(string token, CancellationToken ct = default)
    {
        return await _context.RefreshTokens
            .Include(rt => rt.Admin)
            .Include(rt => rt.Customer)
            .FirstOrDefaultAsync(rt => rt.Token == token, ct);
    }

    public async Task<IEnumerable<RefreshToken>> GetByAdminIdAsync(int adminId, CancellationToken ct = default)
    {
        return await _context.RefreshTokens
            .Where(rt => rt.AdminId == adminId 
                && rt.ExpiresAt > DateTime.UtcNow 
                && rt.RevokedAt == null
                && !rt.IsDeleted)
            .ToListAsync(ct);
    }

    public async Task<IEnumerable<RefreshToken>> GetByCustomerIdAsync(int customerId, CancellationToken ct = default)
    {
        return await _context.RefreshTokens
            .Where(rt => rt.CustomerId == customerId 
                && rt.ExpiresAt > DateTime.UtcNow 
                && rt.RevokedAt == null
                && !rt.IsDeleted)
            .ToListAsync(ct);
    }

    public async Task<RefreshToken> AddAsync(RefreshToken refreshToken, CancellationToken ct = default)
    {
        var entry = await _context.RefreshTokens.AddAsync(refreshToken, ct);
        await _context.SaveChangesAsync(ct);
        return entry.Entity;
    }

    public async Task RevokeAsync(string token, string? ip, CancellationToken ct = default)
    {
        var storedToken = await _context.RefreshTokens.FirstOrDefaultAsync(rt => rt.Token == token, ct);
        if (storedToken != null)
        {
            storedToken.RevokedAt = DateTime.UtcNow;
            storedToken.RevokedByIp = ip;
            await _context.SaveChangesAsync(ct);
        }
    }

    public async Task RevokeAllByAdminIdAsync(int adminId, string? ip, CancellationToken ct = default)
    {
        var tokens = await _context.RefreshTokens
            .Where(rt => rt.AdminId == adminId 
                && rt.ExpiresAt > DateTime.UtcNow 
                && rt.RevokedAt == null
                && !rt.IsDeleted)
            .ToListAsync(ct);
        
        foreach (var token in tokens)
        {
            token.RevokedAt = DateTime.UtcNow;
            token.RevokedByIp = ip;
        }
        await _context.SaveChangesAsync(ct);
    }

    public async Task RevokeAllByCustomerIdAsync(int customerId, string? ip, CancellationToken ct = default)
    {
        var tokens = await _context.RefreshTokens
            .Where(rt => rt.CustomerId == customerId 
                && rt.ExpiresAt > DateTime.UtcNow 
                && rt.RevokedAt == null
                && !rt.IsDeleted)
            .ToListAsync(ct);
        
        foreach (var token in tokens)
        {
            token.RevokedAt = DateTime.UtcNow;
            token.RevokedByIp = ip;
        }
        await _context.SaveChangesAsync(ct);
    }
}