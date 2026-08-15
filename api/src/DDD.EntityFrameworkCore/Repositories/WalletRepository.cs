using Microsoft.EntityFrameworkCore;
using DDD.Domain.Entities;
using DDD.Domain.Interfaces.Repositories;
using DDD.EntityFrameworkCore;

namespace DDD.EntityFrameworkCore.Repositories;

public class WalletRepository : IWalletRepository
{
    private readonly AppDbContext _context;

    public WalletRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<Wallet?> GetByIdAsync(Guid id)
    {
        return await _context.Wallets
            .Include(w => w.Customer)
            .Include(w => w.Transactions)
            .FirstOrDefaultAsync(w => w.Id == id);
    }

    public async Task<IEnumerable<Wallet>> GetByCustomerIdAsync(Guid customerId)
    {
        return await _context.Wallets
            .Where(w => w.CustomerId == customerId)
            .Include(w => w.Transactions)
            .ToListAsync();
    }

    public async Task<Wallet?> GetDefaultAsync(Guid customerId)
    {
        return await _context.Wallets
            .FirstOrDefaultAsync(w => w.CustomerId == customerId && w.IsDefault);
    }

    public async Task<Wallet> AddAsync(Wallet wallet)
    {
        _context.Wallets.Add(wallet);
        await _context.SaveChangesAsync();
        return wallet;
    }

    public async Task UpdateAsync(Wallet wallet)
    {
        _context.Wallets.Update(wallet);
        await _context.SaveChangesAsync();
    }

    public async Task DeleteAsync(Guid id)
    {
        var wallet = await GetByIdAsync(id);
        if (wallet != null)
        {
            _context.Wallets.Remove(wallet);
            await _context.SaveChangesAsync();
        }
    }
}