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

    public Task MergeAsync(Category source, Category target)
    {
        var (from, to, group) = (source.Id, target.Id, target.CategoryGroupId);
        var (oldName, newName) = (source.Name, target.Name);
        var strategy = _context.Database.CreateExecutionStrategy();

        return strategy.ExecuteAsync(async () =>
        {
            await using var transaction = await _context.Database.BeginTransactionAsync();

            // ExecuteUpdate không tự đóng dấu UpdatedAt, thiếu nó thì máy của người dùng không
            // biết giao dịch đã đổi danh mục.
            var now = DateTime.UtcNow;

            await _context.Transactions
                .Where(t => t.CategoryId == from)
                .ExecuteUpdateAsync(set => set
                    .SetProperty(t => t.CategoryId, to)
                    // Client ghi tên danh mục vào Description; để nguyên thì tên đã xoá còn hiện ra.
                    .SetProperty(t => t.Description, t => t.Description == oldName ? newName : t.Description)
                    .SetProperty(t => t.UpdatedAt, now));

            await _context.RecurringRules
                .IgnoreQueryFilters()
                .Where(r => r.CategoryId == from)
                .ExecuteUpdateAsync(set => set
                    .SetProperty(r => r.CategoryId, to)
                    .SetProperty(r => r.Description, r => r.Description == oldName ? newName : r.Description));

            await MergeBudgetsAsync(source, target, now);

            await _context.Categories
                .Where(c => c.ParentCategoryId == from)
                .ExecuteUpdateAsync(set => set
                    .SetProperty(c => c.ParentCategoryId, to)
                    .SetProperty(c => c.CategoryGroupId, group)
                    .SetProperty(c => c.UpdatedAt, now));

            await ShowMergedCategoryAsync(from, target, now);

            await _context.Categories
                .Where(c => c.Id == from)
                .ExecuteUpdateAsync(set => set
                    .SetProperty(c => c.DeletedAt, now)
                    .SetProperty(c => c.UpdatedAt, now));

            await transaction.CommitAsync();
        });
    }

    private async Task MergeBudgetsAsync(Category source, Category target, DateTime now)
    {
        var (from, to) = (source.Id, target.Id);
        var affected = await _context.Budgets
            .FromSql($"""SELECT * FROM "Budgets" WHERE "CategoryId" = {from} OR {from} = ANY("ExtraCategoryIds")""")
            .AsNoTracking()
            .ToListAsync();

        foreach (var budget in affected)
        {
            var ids = budget.CategoryIds.Select(id => id == from ? to : id).Distinct().ToList();
            budget.CategoryId = ids[0];
            budget.ExtraCategoryIds = ids.Skip(1).ToList();

            // Đọc lại từng lượt: ngân sách vừa đổi ở vòng trước cũng có thể trùng với cái này.
            var others = await _context.Budgets
                .AsNoTracking()
                .Where(b => b.CustomerId == budget.CustomerId
                    && b.Id != budget.Id
                    && b.StartDate <= budget.EndDate
                    && b.EndDate >= budget.StartDate)
                .ToListAsync();

            // Danh mục đích đã có ngân sách trong khoảng đó thì giữ của nó: hai ngân sách cho
            // cùng một danh mục cùng kỳ là thứ BudgetService không cho tạo.
            var clashes = others.Any(budget.SharesScopeWith);
            var name = budget.Name == source.Name ? target.Name : budget.Name;

            await _context.Budgets
                .Where(b => b.Id == budget.Id)
                .ExecuteUpdateAsync(set => set
                    .SetProperty(b => b.CategoryId, b => clashes ? b.CategoryId : ids[0])
                    .SetProperty(b => b.ExtraCategoryIds, b => clashes ? b.ExtraCategoryIds : budget.ExtraCategoryIds)
                    .SetProperty(b => b.Name, name)
                    .SetProperty(b => b.DeletedAt, clashes ? (DateTime?)now : null)
                    .SetProperty(b => b.UpdatedAt, now));
        }
    }

    /// <summary>
    /// Ví nào đang dùng một trong hai danh mục thì sau khi gộp phải thấy danh mục đích, kèm cha
    /// của nó — không thì giao dịch vừa chuyển sang nằm ở danh mục không chọn lại được.
    /// </summary>
    private async Task ShowMergedCategoryAsync(Guid from, Category target, DateTime now)
    {
        // SQL viết tay: provider không dịch được Contains trên cột mảng uuid.
        Guid[] merged = [from, target.Id];
        var wallets = await _context.Wallets
            .FromSql($"""SELECT * FROM "Wallets" WHERE "HiddenCategoryIds" && {merged}""")
            .AsNoTracking()
            .Select(w => new { w.Id, w.HiddenCategoryIds })
            .ToListAsync();

        foreach (var wallet in wallets)
        {
            var hidden = wallet.HiddenCategoryIds;
            var stillHidden = hidden.Contains(from) && hidden.Contains(target.Id);
            var updated = hidden
                .Where(id => id != from && (stillHidden || (id != target.Id && id != target.ParentCategoryId)))
                .ToList();

            await _context.Wallets
                .Where(w => w.Id == wallet.Id)
                .ExecuteUpdateAsync(set => set
                    .SetProperty(w => w.HiddenCategoryIds, updated)
                    .SetProperty(w => w.UpdatedAt, now));
        }
    }

    public async Task<bool> IsInUseAsync(Guid categoryId)
    {
        return await _context.Transactions.AnyAsync(t => t.CategoryId == categoryId)
            || await _context.Budgets
                .FromSql($"""SELECT * FROM "Budgets" WHERE "CategoryId" = {categoryId} OR {categoryId} = ANY("ExtraCategoryIds")""")
                .AnyAsync()
            || await _context.RecurringRules.AnyAsync(r => r.CategoryId == categoryId);
    }

    public Task<bool> HasChildrenAsync(Guid categoryId)
    {
        return _context.Categories.AnyAsync(c => c.ParentCategoryId == categoryId);
    }

    public async Task<IReadOnlyDictionary<Guid, int>> GetUsageAsync(Guid customerId) =>
        await _context.Transactions
            .Where(t => t.Wallet!.CustomerId == customerId && t.CategoryId != null)
            .GroupBy(t => t.CategoryId!.Value)
            .Select(g => new { g.Key, Count = g.Count() })
            .ToDictionaryAsync(x => x.Key, x => x.Count);
}
