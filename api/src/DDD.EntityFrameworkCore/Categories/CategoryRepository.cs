using DDD.AdminUsers;
using DDD.EntityFrameworkCore;
using DDD.Transactions;
using Microsoft.EntityFrameworkCore;

namespace DDD.Categories;

public class CategoryRepository : ICategoryRepository
{
    private readonly AppDbContext _context;

    public CategoryRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<Category?> GetByIdAsync(Guid id)
    {
        return await _context.Categories
            .Include(c => c.CategoryGroup)
            .Include(c => c.ParentCategory)
            .FirstOrDefaultAsync(c => c.Id == id);
    }

    public async Task<IEnumerable<Category>> GetVisibleAsync(Guid? customerId)
    {
        return await Visible(customerId)
            .Include(c => c.CategoryGroup)
            .Include(c => c.ParentCategory)
            .OrderBy(c => c.SortOrder)
            .ThenBy(c => c.Name)
            .ToListAsync();
    }

    public async Task<IEnumerable<Category>> GetByGroupIdAsync(Guid groupId, Guid? customerId)
    {
        return await Visible(customerId)
            .Where(c => c.CategoryGroupId == groupId)
            .Include(c => c.CategoryGroup)
            .Include(c => c.ParentCategory)
            .ToListAsync();
    }

    public async Task<IEnumerable<Category>> GetByTransactionTypeAsync(
        TransactionType transactionType, Guid? customerId)
    {
        return await Visible(customerId)
            .Where(c => c.TransactionType == transactionType)
            .Include(c => c.CategoryGroup)
            .Include(c => c.ParentCategory)
            .ToListAsync();
    }

    /// <summary>Admin (customerId null) thấy mọi danh mục; customer thấy hệ thống + của mình.</summary>
    private IQueryable<Category> Visible(Guid? customerId)
    {
        var query = _context.Categories.AsQueryable();

        if (customerId.HasValue)
            query = query.Where(c => c.CustomerId == null || c.CustomerId == customerId.Value);

        return query;
    }

    public async Task<Category> AddAsync(Category category)
    {
        _context.Categories.Add(category);
        await _context.SaveChangesAsync();
        return category;
    }

    public async Task UpdateAsync(Category category)
    {
        _context.Categories.Update(category);
        await _context.SaveChangesAsync();
    }

    public async Task DeleteAsync(Guid id)
    {
        var category = await _context.Categories.FirstOrDefaultAsync(c => c.Id == id);
        if (category != null)
        {
            // Xoá mềm: máy khác cần biết bản ghi này đã bị xoá, xoá cứng thì lần đồng bộ
            // sau chúng không thấy gì và vẫn giữ bản cũ.
            category.DeletedAt = DateTime.UtcNow;
            await _context.SaveChangesAsync();
        }
    }

    public async Task<bool> IsInUseAsync(Guid categoryId)
    {
        return await _context.Transactions.AnyAsync(t => t.CategoryId == categoryId)
            || await _context.Budgets.AnyAsync(b => b.CategoryId == categoryId)
            || await _context.RecurringRules.AnyAsync(r => r.CategoryId == categoryId);
    }

    public Task<bool> HasChildrenAsync(Guid categoryId)
    {
        return _context.Categories.AnyAsync(c => c.ParentCategoryId == categoryId);
    }
}
