using DDD.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;

namespace DDD.Currencies;

public class CurrencyRepository : ICurrencyRepository
{
    private readonly AppDbContext _context;

    public CurrencyRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<Currency?> GetByIdAsync(Guid id)
    {
        return await _context.Currencies.FirstOrDefaultAsync(c => c.Id == id);
    }

    public async Task<Currency?> GetByCodeAsync(string code)
    {
        return await _context.Currencies.FirstOrDefaultAsync(c => c.Code == code);
    }

    public async Task<List<Currency>> GetActiveAsync()
    {
        return await _context.Currencies
            .Where(c => c.IsActive)
            .OrderBy(c => c.SortOrder ?? 999)
            .ThenBy(c => c.Code)
            .ToListAsync();
    }

    public async Task<(IEnumerable<Currency> items, int total)> GetAllPagedAsync(int page = 1, int pageSize = 10, string? search = null)
    {
        var query = _context.Currencies.AsQueryable();

        if (!string.IsNullOrWhiteSpace(search))
        {
            query = query.Where(c => c.Code.Contains(search) || c.Name.Contains(search));
        }

        var total = await query.CountAsync();
        var items = await query
            .OrderBy(c => c.SortOrder ?? 999)
            .ThenBy(c => c.Code)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync();

        return (items, total);
    }

    public async Task<Currency> AddAsync(Currency currency)
    {
        _context.Currencies.Add(currency);
        await _context.SaveChangesAsync();
        return currency;
    }

    public async Task UpdateAsync(Currency currency)
    {
        currency.UpdatedAt = DateTime.UtcNow;
        _context.Currencies.Update(currency);
        await _context.SaveChangesAsync();
    }

    public async Task DeleteAsync(Guid id)
    {
        var currency = await GetByIdAsync(id);
        if (currency != null)
        {
            _context.Currencies.Remove(currency);
            await _context.SaveChangesAsync();
        }
    }
}
