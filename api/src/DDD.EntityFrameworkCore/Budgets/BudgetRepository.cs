using DDD.Categories;
using DDD.EntityFrameworkCore;
using DDD.Wallets;
using Microsoft.EntityFrameworkCore;
using Npgsql;

namespace DDD.Budgets;

public class BudgetRepository : IBudgetRepository
{
    private readonly AppDbContext _context;

    public BudgetRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<Budget?> GetByIdAsync(Guid id)
    {
        return await _context.Budgets
            .Include(b => b.Wallet)
            .Include(b => b.Category)
            .FirstOrDefaultAsync(b => b.Id == id);
    }

    public async Task<IEnumerable<Budget>> GetByCustomerIdAsync(Guid customerId)
    {
        return await _context.Budgets
            .Where(b => b.CustomerId == customerId)
            .Include(b => b.Category)
            .Include(b => b.Wallet)
            .OrderByDescending(b => b.StartDate)
            .ToListAsync();
    }

    public async Task<IEnumerable<Budget>> GetActiveForDateAsync(
        Guid customerId, DateTime date, Guid? walletId = null)
    {
        var query = _context.Budgets
            .Where(b => b.CustomerId == customerId && b.StartDate <= date && b.EndDate >= date);

        if (walletId.HasValue)
        {
            // Ngân sách áp dụng cho mọi ví (WalletId null) cũng chi phối ví đang xem.
            query = query.Where(b => b.WalletId == walletId.Value || b.WalletId == null);
        }

        return await query
            .Include(b => b.Category)
            .Include(b => b.Wallet)
            .ToListAsync();
    }

    public async Task<Budget?> FindOverlappingAsync(
        Guid customerId, Guid? categoryId, Guid? walletId, string currency, DateTime startDate, DateTime endDate)
    {
        // Cùng danh mục nhưng khác loại tiền là hai ngân sách hợp lệ (hạn mức VND và
        // hạn mức USD) nên vẫn phải khớp Currency. Trùng lấp nghĩa là kỳ mới bắt đầu
        // trước khi kỳ cũ kết thúc và kết thúc sau khi kỳ cũ bắt đầu.
        return await _context.Budgets.FirstOrDefaultAsync(b =>
            b.CustomerId == customerId
            && b.CategoryId == categoryId
            && b.WalletId == walletId
            && b.Currency == currency
            && b.StartDate <= endDate
            && b.EndDate >= startDate);
    }

    public async Task<IEnumerable<Budget>> GetDueForRecurrenceAsync(DateTime horizon)
    {
        return await _context.Budgets
            .Where(b => b.IsRecurring && !b.HasRecurredForward && b.IsActive && b.EndDate < horizon)
            .ToListAsync();
    }

    public async Task<Budget> AddAsync(Budget budget)
    {
        _context.Budgets.Add(budget);
        await _context.SaveChangesAsync();
        return budget;
    }

    public async Task<bool> TryAddAsync(Budget budget)
    {
        _context.Budgets.Add(budget);
        try
        {
            await _context.SaveChangesAsync();
            return true;
        }
        catch (DbUpdateException ex) when (
            ex.InnerException is PostgresException { SqlState: PostgresErrorCodes.UniqueViolation })
        {
            // Không gỡ ra thì mọi SaveChanges sau đó trong cùng scope sẽ chèn lại và lỗi tiếp.
            _context.Entry(budget).State = EntityState.Detached;
            return false;
        }
    }

    public async Task UpdateAsync(Budget budget)
    {
        _context.Budgets.Update(budget);
        await _context.SaveChangesAsync();
    }

    // Không đi qua SaveChanges để UpdatedAt giữ nguyên: dấu này là việc riêng của server, đóng
    // dấu thì mọi máy lại tải ngân sách về dù không có gì đổi.
    public async Task<bool> TrySetAlertedLevelAsync(Guid id, BudgetAlertLevel from, BudgetAlertLevel to) =>
        await _context.Budgets
            .Where(b => b.Id == id && b.AlertedLevel == from)
            .ExecuteUpdateAsync(s => s.SetProperty(b => b.AlertedLevel, to)) > 0;

    public async Task DeleteAsync(Guid id)
    {
        var budget = await _context.Budgets.FirstOrDefaultAsync(b => b.Id == id);
        if (budget != null)
        {
            // Xoá mềm: máy khác cần biết bản ghi này đã bị xoá, xoá cứng thì lần đồng bộ
            // sau chúng không thấy gì và vẫn giữ bản cũ.
            budget.DeletedAt = DateTime.UtcNow;
            await _context.SaveChangesAsync();
        }
    }
}
