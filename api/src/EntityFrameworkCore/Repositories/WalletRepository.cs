using Api.Src.Domain.Entities;
using Api.Src.Domain.Interfaces.Repositories;
using Api.Src.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;

namespace Api.Src.EntityFrameworkCore.Repositories;

public class WalletRepository : IWalletRepository
{
    private readonly AppDbContext _context;

    public WalletRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<Wallet?> GetByIdAsync(int id, CancellationToken ct = default)
    {
        return await _context.Wallets
            .Include(w => w.Customer)
            .FirstOrDefaultAsync(w => w.Id == id, ct);
    }

    public async Task<Wallet?> GetByCustomerIdAsync(int customerId, CancellationToken ct = default)
    {
        return await _context.Wallets
            .Where(w => w.CustomerId == customerId && w.IsDefault && !w.IsDeleted)
            .FirstOrDefaultAsync(ct);
    }

    public async Task<IEnumerable<Wallet>> GetAllByCustomerIdAsync(int customerId, CancellationToken ct = default)
    {
        return await _context.Wallets
            .Where(w => w.CustomerId == customerId && !w.IsDeleted)
            .OrderByDescending(w => w.IsDefault)
            .ThenBy(w => w.Name)
            .ToListAsync(ct);
    }

    public async Task<Wallet> AddAsync(Wallet wallet, CancellationToken ct = default)
    {
        var entry = await _context.Wallets.AddAsync(wallet, ct);
        return entry.Entity;
    }

    public Task UpdateAsync(Wallet wallet, CancellationToken ct = default)
    {
        _context.Wallets.Update(wallet);
        return Task.CompletedTask;
    }

    public async Task DeleteAsync(int id, CancellationToken ct = default)
    {
        var wallet = new Wallet { Id = id };
        _context.Wallets.Remove(wallet);
    }
}