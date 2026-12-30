using DDD.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;

namespace DDD.WalletShares;

public class WalletShareRepository : IWalletShareRepository
{
    private readonly AppDbContext _context;

    public WalletShareRepository(AppDbContext context)
    {
        _context = context;
    }

    private IQueryable<WalletShare> WithDetails => _context.WalletShares
        .Include(s => s.Wallet!).ThenInclude(w => w.Customer)
        .Include(s => s.Customer);

    public async Task<WalletShare?> GetByIdAsync(Guid id) =>
        await WithDetails.FirstOrDefaultAsync(s => s.Id == id);

    public async Task<WalletSharePermission?> GetPermissionAsync(Guid walletId, Guid customerId) =>
        await _context.WalletShares
            .Where(s => s.WalletId == walletId && s.CustomerId == customerId && s.AcceptedAt != null)
            .Select(s => (WalletSharePermission?)s.Permission)
            .FirstOrDefaultAsync();

    public async Task<IReadOnlyList<WalletShare>> GetByWalletAsync(Guid walletId) =>
        await WithDetails
            .Where(s => s.WalletId == walletId)
            .OrderBy(s => s.CreatedAt)
            .ToListAsync();

    public async Task<WalletShare?> GetAcceptedAsync(Guid walletId, Guid customerId) =>
        await WithDetails.FirstOrDefaultAsync(
            s => s.WalletId == walletId && s.CustomerId == customerId && s.AcceptedAt != null);

    public async Task<IReadOnlyList<WalletShare>> GetAcceptedByCustomerAsync(Guid customerId) =>
        await WithDetails
            .Where(s => s.CustomerId == customerId && s.AcceptedAt != null)
            .OrderBy(s => s.AcceptedAt)
            .ToListAsync();

    public async Task<IReadOnlyList<WalletShare>> GetPendingByEmailAsync(string normalizedEmail) =>
        await WithDetails
            .Where(s => s.InvitedEmail == normalizedEmail && s.AcceptedAt == null)
            .OrderByDescending(s => s.CreatedAt)
            .ToListAsync();

    public async Task<bool> HasMembersAsync(Guid walletId) =>
        await _context.WalletShares.AnyAsync(s => s.WalletId == walletId && s.AcceptedAt != null);

    public async Task AddAsync(WalletShare share)
    {
        _context.WalletShares.Add(share);
        await _context.SaveChangesAsync();
    }

    public async Task UpdateAsync(WalletShare share)
    {
        // Không gọi Update(): nó đánh dấu sửa cả ví đi kèm, và ví bị đóng dấu UpdatedAt mới.
        _context.Entry(share).State = EntityState.Modified;
        await _context.SaveChangesAsync();
    }

    public async Task DeleteAsync(WalletShare share)
    {
        _context.WalletShares.Remove(share);
        await _context.SaveChangesAsync();
    }
}
