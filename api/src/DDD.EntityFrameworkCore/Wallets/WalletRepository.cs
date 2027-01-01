using DDD.Customers;
using DDD.EntityFrameworkCore;
using DDD.Transactions;
using Microsoft.EntityFrameworkCore;

namespace DDD.Wallets;

public class WalletRepository : IWalletRepository
{
    private readonly AppDbContext _context;

    public WalletRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<Wallet?> GetByIdAsync(Guid id)
    {
        // Không Include Transactions: số dư đã tính bằng SUM ở ITransactionRepository,
        // nạp toàn bộ giao dịch chỉ để đọc thông tin ví là lãng phí.
        return await _context.Wallets
            .Include(w => w.Customer)
            .FirstOrDefaultAsync(w => w.Id == id);
    }

    public async Task<IEnumerable<Wallet>> GetByCustomerIdAsync(Guid customerId)
    {
        return await _context.Wallets
            .Where(w => w.CustomerId == customerId)
            .OrderBy(w => w.SortOrder == null)
            .ThenBy(w => w.SortOrder)
            .ThenByDescending(w => w.IsDefault)
            .ThenBy(w => w.Name)
            .ToListAsync();
    }

    public async Task<Wallet?> GetDefaultAsync(Guid customerId)
    {
        return await _context.Wallets
            .FirstOrDefaultAsync(w => w.CustomerId == customerId && w.IsDefault);
    }

    public async Task<string?> GetMainCurrencyAsync(Guid customerId) =>
        await _context.Wallets
            .Where(w => w.CustomerId == customerId)
            .OrderByDescending(w => w.IsDefault)
            .ThenBy(w => w.CreatedAt)
            .Select(w => w.Currency)
            .FirstOrDefaultAsync();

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
        var wallet = await _context.Wallets.FirstOrDefaultAsync(w => w.Id == id);
        if (wallet == null) return;

        var now = DateTime.UtcNow;

        // Xoá mềm ví, và xoá mềm luôn giao dịch của nó — nếu để lại, giao dịch sẽ thành
        // mồ côi và vẫn lọt vào các thống kê tính theo người dùng.
        wallet.DeletedAt = now;

        await _context.Transactions
            .Where(t => t.WalletId == id)
            .ExecuteUpdateAsync(setters => setters.SetProperty(t => t.DeletedAt, now));

        // Để nguyên thì job nền vẫn sinh giao dịch vào ví đã xoá.
        await DisableRecurringRulesAsync(id);

        await _context.SaveChangesAsync();
    }

    public Task DisableRecurringRulesAsync(Guid id) =>
        _context.RecurringRules
            .IgnoreQueryFilters()
            .Where(r => r.WalletId == id)
            .ExecuteUpdateAsync(setters => setters.SetProperty(r => r.IsActive, false));

    public async Task<IReadOnlyList<Wallet>> GetCreditWalletsWithDueDayAsync() =>
        await _context.Wallets
            .AsNoTracking()
            .Include(w => w.Customer)
            .Where(w => w.WalletType == WalletType.Credit && w.IsActive && w.PaymentDueDay != null)
            .ToListAsync();

    public async Task<bool> TryMarkCreditDueNotifiedAsync(Guid id, DateOnly dueDate) =>
        // Không đóng dấu UpdatedAt: máy của người dùng không cần tải lại ví vì chuyện này.
        await _context.Wallets
            .Where(w => w.Id == id && w.CreditDueNotifiedFor != dueDate)
            .ExecuteUpdateAsync(set => set.SetProperty(w => w.CreditDueNotifiedFor, dueDate)) > 0;
}
