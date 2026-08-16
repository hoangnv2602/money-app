using Microsoft.EntityFrameworkCore;
using DDD.Domain.Entities;
using DDD.Domain.Interfaces.Repositories;
using DDD.EntityFrameworkCore;

namespace DDD.EntityFrameworkCore.Repositories;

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
            .OrderByDescending(b => b.Year)
            .ThenByDescending(b => b.Month)
            .ToListAsync();
    }

    public async Task<IEnumerable<Budget>> GetByMonthYearAsync(
        Guid customerId, int month, int year, Guid? walletId = null)
    {
        var query = _context.Budgets
            .Where(b => b.CustomerId == customerId && b.Month == month && b.Year == year);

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

    public async Task<Budget?> FindDuplicateAsync(
        Guid customerId, Guid? categoryId, Guid? walletId, string currency, int month, int year)
    {
        // Khoá phải khớp đúng unique index: cùng danh mục nhưng khác loại tiền là hai
        // ngân sách hợp lệ (hạn mức VND và hạn mức USD).
        return await _context.Budgets.FirstOrDefaultAsync(b =>
            b.CustomerId == customerId
            && b.CategoryId == categoryId
            && b.WalletId == walletId
            && b.Currency == currency
            && b.Month == month
            && b.Year == year);
    }

    public async Task<Budget> AddAsync(Budget budget)
    {
        _context.Budgets.Add(budget);
        await _context.SaveChangesAsync();
        return budget;
    }

    public async Task UpdateAsync(Budget budget)
    {
        _context.Budgets.Update(budget);
        await _context.SaveChangesAsync();
    }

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
