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
            .Include(b => b.Book)
            .Include(b => b.Category)
            .FirstOrDefaultAsync(b => b.Id == id);
    }

    public async Task<IEnumerable<Budget>> GetByBookIdAsync(Guid bookId)
    {
        return await _context.Budgets
            .Where(b => b.BookId == bookId)
            .Include(b => b.Category)
            .ToListAsync();
    }

    public async Task<IEnumerable<Budget>> GetByMonthYearAsync(Guid bookId, int month, int year)
    {
        return await _context.Budgets
            .Where(b => b.BookId == bookId && b.Month == month && b.Year == year)
            .Include(b => b.Category)
            .ToListAsync();
    }

    public async Task<Budget?> GetByBookAndCategoryAsync(Guid bookId, Guid categoryId, int month, int year)
    {
        return await _context.Budgets
            .FirstOrDefaultAsync(b => b.BookId == bookId && b.CategoryId == categoryId && b.Month == month && b.Year == year);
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
        var budget = await GetByIdAsync(id);
        if (budget != null)
        {
            _context.Budgets.Remove(budget);
            await _context.SaveChangesAsync();
        }
    }
}