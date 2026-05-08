using Api.Src.Domain.Entities;
using Api.Src.Domain.Interfaces.Repositories;
using Api.Src.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;

namespace Api.Src.EntityFrameworkCore.Repositories;

public class CategoryGroupRepository : ICategoryGroupRepository
{
    private readonly AppDbContext _context;

    public CategoryGroupRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<CategoryGroup?> GetByIdAsync(int id, CancellationToken ct = default)
    {
        return await _context.CategoryGroups
            .Include(cg => cg.Categories)
            .FirstOrDefaultAsync(cg => cg.Id == id, ct);
    }

    public async Task<CategoryGroup?> GetByCodeAsync(string code, CancellationToken ct = default)
    {
        return await _context.CategoryGroups
            .Include(cg => cg.Categories)
            .FirstOrDefaultAsync(cg => cg.Code == code, ct);
    }

    public async Task<IEnumerable<CategoryGroup>> GetAllAsync(CancellationToken ct = default)
    {
        return await _context.CategoryGroups
            .Where(cg => !cg.IsDeleted)
            .OrderBy(cg => cg.DisplayOrder)
            .ToListAsync(ct);
    }

    public async Task<IEnumerable<CategoryGroup>> GetAllWithCategoriesAsync(CancellationToken ct = default)
    {
        return await _context.CategoryGroups
            .Where(cg => !cg.IsDeleted)
            .Include(cg => cg.Categories.Where(c => !c.IsDeleted))
            .OrderBy(cg => cg.DisplayOrder)
            .ToListAsync(ct);
    }

    public async Task<CategoryGroup> AddAsync(CategoryGroup group, CancellationToken ct = default)
    {
        var entry = await _context.CategoryGroups.AddAsync(group, ct);
        return entry.Entity;
    }

    public Task UpdateAsync(CategoryGroup group, CancellationToken ct = default)
    {
        _context.CategoryGroups.Update(group);
        return Task.CompletedTask;
    }

    public async Task DeleteAsync(int id, CancellationToken ct = default)
    {
        var group = await _context.CategoryGroups.FindAsync(new object[] { id }, ct);
        if (group != null)
        {
            group.IsDeleted = true;
            group.DeletionTime = DateTime.UtcNow;
        }
    }
}

public class CategoryRepository : ICategoryRepository
{
    private readonly AppDbContext _context;

    public CategoryRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<Category?> GetByIdAsync(int id, CancellationToken ct = default)
    {
        return await _context.Categories
            .Include(c => c.CategoryGroup)
            .FirstOrDefaultAsync(c => c.Id == id, ct);
    }

    public async Task<IEnumerable<Category>> GetAllAsync(CancellationToken ct = default)
    {
        return await _context.Categories
            .Where(c => !c.IsDeleted)
            .Include(c => c.CategoryGroup)
            .OrderBy(c => c.CategoryGroupId)
            .ThenBy(c => c.DisplayOrder)
            .ToListAsync(ct);
    }

    public async Task<IEnumerable<Category>> GetByGroupIdAsync(int groupId, CancellationToken ct = default)
    {
        return await _context.Categories
            .Where(c => c.CategoryGroupId == groupId && !c.IsDeleted)
            .OrderBy(c => c.DisplayOrder)
            .ToListAsync(ct);
    }

    public async Task<IEnumerable<Category>> GetDefaultCategoriesAsync(CancellationToken ct = default)
    {
        return await _context.Categories
            .Where(c => c.IsDefault && !c.IsDeleted)
            .Include(c => c.CategoryGroup)
            .OrderBy(c => c.CategoryGroupId)
            .ThenBy(c => c.DisplayOrder)
            .ToListAsync(ct);
    }

    public async Task<Category> AddAsync(Category category, CancellationToken ct = default)
    {
        var entry = await _context.Categories.AddAsync(category, ct);
        return entry.Entity;
    }

    public Task UpdateAsync(Category category, CancellationToken ct = default)
    {
        _context.Categories.Update(category);
        return Task.CompletedTask;
    }

    public async Task DeleteAsync(int id, CancellationToken ct = default)
    {
        var category = await _context.Categories.FindAsync(new object[] { id }, ct);
        if (category != null)
        {
            category.IsDeleted = true;
            category.DeletionTime = DateTime.UtcNow;
        }
    }

    public async Task<bool> HasTransactionsAsync(int categoryId, CancellationToken ct = default)
    {
        return await _context.Transactions
            .AnyAsync(t => t.CategoryId == categoryId && !t.IsDeleted, ct);
    }
}