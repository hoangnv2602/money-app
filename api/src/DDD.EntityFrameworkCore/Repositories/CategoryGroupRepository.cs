using Microsoft.EntityFrameworkCore;
using DDD.Domain.Entities;
using DDD.Domain.Interfaces.Repositories;
using DDD.EntityFrameworkCore;

namespace DDD.EntityFrameworkCore.Repositories;

public class CategoryGroupRepository : ICategoryGroupRepository
{
    private readonly AppDbContext _context;

    public CategoryGroupRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<CategoryGroup?> GetByIdAsync(Guid id)
    {
        return await _context.CategoryGroups
            .Include(cg => cg.Children)
            .Include(cg => cg.Categories)
            .FirstOrDefaultAsync(cg => cg.Id == id);
    }

    public async Task<IEnumerable<CategoryGroup>> GetAllAsync()
    {
        return await _context.CategoryGroups
            .Include(cg => cg.Children)
            .Include(cg => cg.Categories)
            .ToListAsync();
    }

    public async Task<(IEnumerable<CategoryGroup> items, int total)> GetAllPagedAsync(int page = 1, int pageSize = 10, string? search = null)
    {
        var query = _context.CategoryGroups
            .Include(cg => cg.Categories)
            .AsQueryable();

        if (!string.IsNullOrWhiteSpace(search))
        {
            query = query.Where(cg => cg.Name.Contains(search));
        }

        var total = await query.CountAsync();
        var items = await query
            .OrderBy(cg => cg.SortOrder ?? 999)
            .ThenBy(cg => cg.Name)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync();

        return (items, total);
    }

    public async Task<IEnumerable<CategoryGroup>> GetWithChildrenAsync()
    {
        return await _context.CategoryGroups
            .Where(cg => cg.ParentId == null)
            .Include(cg => cg.Children)
            .Include(cg => cg.Categories)
            .ToListAsync();
    }

    public async Task<CategoryGroup> AddAsync(CategoryGroup categoryGroup)
    {
        _context.CategoryGroups.Add(categoryGroup);
        await _context.SaveChangesAsync();
        return categoryGroup;
    }

    public async Task UpdateAsync(CategoryGroup categoryGroup)
    {
        _context.CategoryGroups.Update(categoryGroup);
        await _context.SaveChangesAsync();
    }

    public async Task DeleteAsync(Guid id)
    {
        var categoryGroup = await GetByIdAsync(id);
        if (categoryGroup != null)
        {
            _context.CategoryGroups.Remove(categoryGroup);
            await _context.SaveChangesAsync();
        }
    }
}